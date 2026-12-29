# Week 4a: Every Line and Every Step in GDB

This is the second notebook of [Week 4](WEEK004.md), *Hex: Binary for People and Reading a Memory Dump*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `hex.asm`: the source code

```nasm
;
; FILE: hex.asm
;
; DESCRIPTION:
; Shows a byte as two hex digits.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 42                            ; number to show

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Digits:
  db        "0123456789ABCDEF"                                  ; the sixteen digits
Text:
  db        "%d is %c%c", 10, 0                                 ; line for number and digits

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a number in hex.
;
; @details The upper four bits choose the first digit, and the lower four bits the second one.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rax, [Digits]                                       ; load address of the digits
  mov       r10d, NUMBER                                        ; load the number
  shr       r10d, 4                                             ; keep the upper four bits
  movzx     r8d, byte [rax+r10]                                 ; load the first digit
  mov       r10d, NUMBER                                        ; load the number again
  and       r10d, 15                                            ; keep the lower four bits
  movzx     r9d, byte [rax+r10]                                 ; load the second digit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show everything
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
| 18       | `NUMBER equ 42`             | It gives a number a name: `NUMBER` means `42` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Digits:`                   | A name for the memory that follows. In the code, `Digits` is the address of its first byte, and `[Digits]` is what lies there. |
| 26       | `db "0123456789ABCDEF"`     | It writes text into memory. `db` means 1 byte for each letter. |
| 27       | `Text:`                     | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "%d is %c%c", 10, 0`    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                     | The function `main` begins here. What it does: Shows a number in hex. |
| 45       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `sub rsp, 40`               | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `lea rax, [Digits]`         | It works out the address of `Digits` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 48       | `mov r10d, NUMBER`          | It puts the number `NUMBER` (that is 42) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 49       | `shr r10d, 4`               | It moves all bits of `r10d` 4 places to the right. Zeros come in at the left. That is the same as dividing by 16, and the rest is lost. Writing to `r10d` sets the upper half of `r10` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 50       | `movzx r8d, byte [rax+r10]` | It copies the number in memory at the address in `rax` plus `r10` (1 byte) into the larger register `r8d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 51       | `mov r10d, NUMBER`          | It puts the number `NUMBER` (that is 42) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 52       | `and r10d, 15`              | It keeps the bits of `r10d` where the number 15 also has a 1, and sets all others to 0. Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 53       | `movzx r9d, byte [rax+r10]` | It copies the number in memory at the address in `rax` plus `r10` (1 byte) into the larger register `r9d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 54       | `lea rcx, [Text]`           | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `mov edx, NUMBER`           | It puts the number `NUMBER` (that is 42) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 56       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 57       | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 58       | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 59       | `add rsp, 40`               | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 60       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `hex` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK004
PS> nasm -f win64 hex.asm
PS> gcc hex.obj -o hex.exe
PS> gdb -q .\hex.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6bf5d1450 in main ()
(gdb) x/i $rip
=> 0x7ff6bf5d1450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 4 hex
```

#### Step 1 of 14, line 46: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d1450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf5d7170     140697749254512        r8  0x7f7190           8352144              * rip    0x7ff6bf5d1454     <main+4>
  rbx 0x7ff6bf5d7040     140697749254208        r9  0x7f3618           8336920                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb4c327c60223     198750278910499        cs     0x33               51
  rdx 0x7eaf90           8302480                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf5d7040
0x5ffe80:    0x0000000000000001    0x00007ff6bf5d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff6bf5d1450` and is now `0x7ff6bf5d1454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 14, line 47: `lea rax, [Digits]`

*load address of the digits*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d1454 <main+4>:    lea    rax,[rip+0x1ba5]        # 0x7ff6bf5d3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6bf5d3000     140697749237760        r8  0x7f7190           8352144              * rip    0x7ff6bf5d145b     <main+11>
  rbx 0x7ff6bf5d7040     140697749254208        r9  0x7f3618           8336920                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb4c327c60223     198750278910499        cs     0x33               51
  rdx 0x7eaf90           8302480                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf5d7040
0x5ffe80:    0x0000000000000001    0x00007ff6bf5d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf5d3000` goes into `rax`. This is the address of `Digits`.
- **Registers:**  `rax` was `0x7ff6bf5d7170` and is now `0x7ff6bf5d3000`. `rip` was `0x7ff6bf5d1454` and is now `0x7ff6bf5d145b`. The instruction is 7 bytes long (`48 8d 05 a5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 14, line 48: `mov r10d, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d145b <main+11>:    mov    r10d,0x2a
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf5d3000     140697749237760        r8  0x7f7190           8352144              * rip    0x7ff6bf5d1461     <main+17>
  rbx 0x7ff6bf5d7040     140697749254208        r9  0x7f3618           8336920                eflags 0x206              [ PF IF ]
  rcx 0x1                1                    * r10 0x2a               42                     cs     0x33               51
  rdx 0x7eaf90           8302480                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf5d7040
0x5ffe80:    0x0000000000000001    0x00007ff6bf5d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number 42 (in hex `0x2a`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x27c60223`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0xb4c327c60223` and is now `0x2a`. `rip` was `0x7ff6bf5d145b` and is now `0x7ff6bf5d1461`. The instruction is 6 bytes long (`41 ba 2a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 14, line 49: `shr r10d, 4`

*keep the upper four bits*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d1461 <main+17>:    shr    r10d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf5d3000     140697749237760        r8  0x7f7190           8352144              * rip    0x7ff6bf5d1465     <main+21>
  rbx 0x7ff6bf5d7040     140697749254208        r9  0x7f3618           8336920              * eflags 0x203              [ CF IF ]
  rcx 0x1                1                    * r10 0x2                2                      cs     0x33               51
  rdx 0x7eaf90           8302480                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf5d7040
0x5ffe80:    0x0000000000000001    0x00007ff6bf5d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** It moves all bits of `r10d` 4 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0010 1010 before = 420000 0000 0000 0000 0000 0000 0000 0010 after = 2`
- **Registers:**  `r10` was `0x2a` and is now `0x2`. `rip` was `0x7ff6bf5d1461` and is now `0x7ff6bf5d1465`. The instruction is 4 bytes long (`41 c1 ea 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 14, line 50: `movzx r8d, byte [rax+r10]`

*load the first digit*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d1465 <main+21>:    movzx  r8d,BYTE PTR [rax+r10*1]
(gdb) x/1xb 0x7ff6bf5d3002
0x7ff6bf5d3002 <__data_start__+2>:    0x32
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf5d3000     140697749237760      * r8  0x32               50                   * rip    0x7ff6bf5d146a     <main+26>
  rbx 0x7ff6bf5d7040     140697749254208        r9  0x7f3618           8336920                eflags 0x203              [ CF IF ]
  rcx 0x1                1                      r10 0x2                2                      cs     0x33               51
  rdx 0x7eaf90           8302480                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf5d7040
0x5ffe80:    0x0000000000000001    0x00007ff6bf5d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff6bf5d3002
0x7ff6bf5d3002 <__data_start__+2>:    0x32
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6bf5d3000` and `r10` holds `2`. It calculates `rax+r10` and gets `0x7ff6bf5d3002`. That is the place that we call `Digits+2`. It takes the small number 50 (in hex `0x32`) from the memory at `[rax+r10]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is 50 (in hex `0x32`).
- **Registers:**  `r8` was `0x7f7190` and is now `0x32`. `rip` was `0x7ff6bf5d1465` and is now `0x7ff6bf5d146a`. The instruction is 5 bytes long (`46 0f b6 04 10`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf5d3002` (`Digits+2`): `32`. The lowest byte stands first. Reading does not change them.

#### Step 6 of 14, line 51: `mov r10d, NUMBER`

*load the number again*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d146a <main+26>:    mov    r10d,0x2a
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf5d3000     140697749237760        r8  0x32               50                   * rip    0x7ff6bf5d1470     <main+32>
  rbx 0x7ff6bf5d7040     140697749254208        r9  0x7f3618           8336920                eflags 0x203              [ CF IF ]
  rcx 0x1                1                    * r10 0x2a               42                     cs     0x33               51
  rdx 0x7eaf90           8302480                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf5d7040
0x5ffe80:    0x0000000000000001    0x00007ff6bf5d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number 42 (in hex `0x2a`) into `r10d`. That fills 4 bytes. Before, `r10d` held `2`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x2` and is now `0x2a`. `rip` was `0x7ff6bf5d146a` and is now `0x7ff6bf5d1470`. The instruction is 6 bytes long (`41 ba 2a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 14, line 52: `and r10d, 15`

*keep the lower four bits*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d1470 <main+32>:    and    r10d,0xf
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf5d3000     140697749237760        r8  0x32               50                   * rip    0x7ff6bf5d1474     <main+36>
  rbx 0x7ff6bf5d7040     140697749254208        r9  0x7f3618           8336920              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                    * r10 0xa                10                     cs     0x33               51
  rdx 0x7eaf90           8302480                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf5d7040
0x5ffe80:    0x0000000000000001    0x00007ff6bf5d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0010 1010 first0000 0000 0000 0000 0000 0000 0000 1111 second0000 0000 0000 0000 0000 0000 0000 1010 result = 10`
- **Registers:**  `r10` was `0x2a` and is now `0xa`. `rip` was `0x7ff6bf5d1470` and is now `0x7ff6bf5d1474`. The instruction is 4 bytes long (`41 83 e2 0f`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 14, line 53: `movzx r9d, byte [rax+r10]`

*load the second digit*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d1474 <main+36>:    movzx  r9d,BYTE PTR [rax+r10*1]
(gdb) x/1xb 0x7ff6bf5d300a
0x7ff6bf5d300a <__data_start__+10>:    0x41
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf5d3000     140697749237760        r8  0x32               50                   * rip    0x7ff6bf5d1479     <main+41>
  rbx 0x7ff6bf5d7040     140697749254208      * r9  0x41               65                     eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xa                10                     cs     0x33               51
  rdx 0x7eaf90           8302480                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf5d7040
0x5ffe80:    0x0000000000000001    0x00007ff6bf5d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff6bf5d300a
0x7ff6bf5d300a <__data_start__+10>:    0x41
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6bf5d3000` and `r10` holds 10 (in hex `0xa`). It calculates `rax+r10` and gets `0x7ff6bf5d300a`. That is the place that we call `Digits+10`. It takes the small number 65 (in hex `0x41`) from the memory at `[rax+r10]` (1 byte) and puts it into the larger `r9d` (4 bytes). The new upper bits are filled with 0. The result is 65 (in hex `0x41`).
- **Registers:**  `r9` was `0x7f3618` and is now `0x41`. `rip` was `0x7ff6bf5d1474` and is now `0x7ff6bf5d1479`. The instruction is 5 bytes long (`46 0f b6 0c 10`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf5d300a` (`Digits+10`): `41`. The lowest byte stands first. Reading does not change them.

#### Step 9 of 14, line 54: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d1479 <main+41>:    lea    rcx,[rip+0x1b90]        # 0x7ff6bf5d3010 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf5d3000     140697749237760        r8  0x32               50                   * rip    0x7ff6bf5d1480     <main+48>
  rbx 0x7ff6bf5d7040     140697749254208        r9  0x41               65                     eflags 0x206              [ PF IF ]
* rcx 0x7ff6bf5d3010     140697749237776        r10 0xa                10                     cs     0x33               51
  rdx 0x7eaf90           8302480                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf5d7040
0x5ffe80:    0x0000000000000001    0x00007ff6bf5d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf5d3010` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6bf5d3010`. `rip` was `0x7ff6bf5d1479` and is now `0x7ff6bf5d1480`. The instruction is 7 bytes long (`48 8d 0d 90 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 14, line 55: `mov edx, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d1480 <main+48>:    mov    edx,0x2a
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf5d3000     140697749237760        r8  0x32               50                   * rip    0x7ff6bf5d1485     <main+53>
  rbx 0x7ff6bf5d7040     140697749254208        r9  0x41               65                     eflags 0x206              [ PF IF ]
  rcx 0x7ff6bf5d3010     140697749237776        r10 0xa                10                     cs     0x33               51
* rdx 0x2a               42                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf5d7040
0x5ffe80:    0x0000000000000001    0x00007ff6bf5d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number 42 (in hex `0x2a`) into `edx`. That fills 4 bytes. Before, `edx` held `0x7eaf90`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7eaf90` and is now `0x2a`. `rip` was `0x7ff6bf5d1480` and is now `0x7ff6bf5d1485`. The instruction is 5 bytes long (`ba 2a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 14, line 56: `call printf`

*show everything*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d1485 <main+53>:    call   0x7ff6bf5d25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x9                9                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf5d148a     <main.main_Pop_Regi…
  rbx 0x7ff6bf5d7040     140697749254208      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x0000000000000032    0x0000000000000041
0x5ffe80:    0x0000000000000001    0x00007ff6bf5d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6bf5d3000` and is now `0x9`. `rcx` was `0x7ff6bf5d3010` and is now `0x5ffdb0`. `rdx` was `0x2a` and is now `0x10000`. `r8` was `0x32` and is now `0x7ffffffffffffffc`. `r9` was `0x41` and is now `0x2042`. `r10` was `0xa` and is now `0x5ff880`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff6bf5d1485` and is now `0x7ff6bf5d148a`. The instruction is 5 bytes long (`e8 56 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 14, line 58: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d148a <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf5d148c     <main.main_Pop_Regi…
  rbx 0x7ff6bf5d7040     140697749254208        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x0000000000000032    0x0000000000000041
0x5ffe80:    0x0000000000000001    0x00007ff6bf5d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `9`.
- **Registers:**  `rax` was `0x9` and is now `0x0`. `rip` was `0x7ff6bf5d148a` and is now `0x7ff6bf5d148c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 14, line 59: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d148c <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf5d1490     <main.main_Pop_Regi…
  rbx 0x7ff6bf5d7040     140697749254208        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6bf5d10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6bf5d14a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff6bf5d148c` and is now `0x7ff6bf5d1490`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 14 of 14, line 60: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6bf5d1490 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf5d10c9     <__tmainCRTStartup+…
  rbx 0x7ff6bf5d7040     140697749254208        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x7eaf90           8302480                es     0x2b               43
  rbp 0x7ff6bf5d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7ede40           8314432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6bf5d14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/28xb 0x7ff6bf5d3000
0x7ff6bf5d3000 <__data_start__>:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x7ff6bf5d3008 <__data_start__+8>:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x7ff6bf5d3010 <Text>:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x7ff6bf5d3018 <Text+8>:    0x25    0x63    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6bf5d10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6bf5d1490` and is now `0x7ff6bf5d10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 5d bf f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

[Back to Week 4](WEEK004.md)
