# Week 40a: Every Line and Every Step in GDB

This is the second notebook of [Week 40](WEEK040.md), *Text on the Screen: printf, the Windows API and Color*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `formats.asm`: the source code

```nasm
;
; FILE: formats.asm
;
; DESCRIPTION:
; Shows one number in many ways.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 65                            ; number to show

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Decimal:
  db        "%%d    [%d]", 10, 0                                ; decimal
Text_Wide:
  db        "%%6d   [%6d]", 10, 0                               ; six places
Text_Left:
  db        "%%-6d  [%-6d]", 10, 0                              ; six places, at the left
Text_Zeros:
  db        "%%06d  [%06d]", 10, 0                              ; six places with zeros
Text_Hex:
  db        "%%X    [%X]", 10, 0                                ; hex
Text_Letter:
  db        "%%c    [%c]", 10, 0                                ; letter

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Hands the same number to printf six times.
;
; @details Only the text decides what appears.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Text_Decimal]                                 ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Wide]                                    ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Left]                                    ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Zeros]                                   ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Hex]                                     ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Letter]                                  ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                   | **What it does**                                             |
| -------- | -------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`              | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`            | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`              | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `NUMBER equ 65`            | It gives a number a name: `NUMBER` means `65` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`            | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Text_Decimal:`            | A name for the memory that follows. In the code, `Text_Decimal` is the address of its first byte, and `[Text_Decimal]` is what lies there. |
| 26       | `db "%%d [%d]", 10, 0`     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Wide:`               | A name for the memory that follows. In the code, `Text_Wide` is the address of its first byte, and `[Text_Wide]` is what lies there. |
| 28       | `db "%%6d [%6d]", 10, 0`   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Left:`               | A name for the memory that follows. In the code, `Text_Left` is the address of its first byte, and `[Text_Left]` is what lies there. |
| 30       | `db "%%-6d [%-6d]", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 31       | `Text_Zeros:`              | A name for the memory that follows. In the code, `Text_Zeros` is the address of its first byte, and `[Text_Zeros]` is what lies there. |
| 32       | `db "%%06d [%06d]", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 33       | `Text_Hex:`                | A name for the memory that follows. In the code, `Text_Hex` is the address of its first byte, and `[Text_Hex]` is what lies there. |
| 34       | `db "%%X [%X]", 10, 0`     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 35       | `Text_Letter:`             | A name for the memory that follows. In the code, `Text_Letter` is the address of its first byte, and `[Text_Letter]` is what lies there. |
| 36       | `db "%%c [%c]", 10, 0`     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 42       | `section .text`            | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 52       | `main:`                    | The function `main` begins here. What it does: Hands the same number to printf six times. |
| 53       | `.main_Push_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 54       | `sub rsp, 40`              | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 55       | `lea rcx, [Text_Decimal]`  | It works out the address of `Text_Decimal` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `mov edx, NUMBER`          | It puts the number `NUMBER` (that is 65) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 57       | `call printf`              | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 58       | `lea rcx, [Text_Wide]`     | It works out the address of `Text_Wide` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 59       | `mov edx, NUMBER`          | It puts the number `NUMBER` (that is 65) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 60       | `call printf`              | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 61       | `lea rcx, [Text_Left]`     | It works out the address of `Text_Left` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `mov edx, NUMBER`          | It puts the number `NUMBER` (that is 65) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 63       | `call printf`              | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 64       | `lea rcx, [Text_Zeros]`    | It works out the address of `Text_Zeros` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `mov edx, NUMBER`          | It puts the number `NUMBER` (that is 65) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 66       | `call printf`              | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 67       | `lea rcx, [Text_Hex]`      | It works out the address of `Text_Hex` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `mov edx, NUMBER`          | It puts the number `NUMBER` (that is 65) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 69       | `call printf`              | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 70       | `lea rcx, [Text_Letter]`   | It works out the address of `Text_Letter` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `mov edx, NUMBER`          | It puts the number `NUMBER` (that is 65) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 72       | `call printf`              | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 73       | `.main_Pop_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 74       | `xor eax, eax`             | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 75       | `add rsp, 40`              | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 76       | `ret`                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `formats` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK040
PS> nasm -f win64 formats.asm
PS> gcc formats.obj -o formats.exe
PS> gdb -q .\formats.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff60af41450 in main ()
(gdb) x/i $rip
=> 0x7ff60af41450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 40 formats
```

#### Step 1 of 22, line 54: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff60af41450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff60af47170     140694722474352        r8  0x6d71f0           7172592              * rip    0x7ff60af41454     <main+4>
  rbx 0x7ff60af47040     140694722474048        r9  0x6d3718           7157528                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc8182110271c     220005959477020        cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60af47040
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff60af41450` and is now `0x7ff60af41454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 22, line 55: `lea rcx, [Text_Decimal]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60af41454 <main+4>:    lea    rcx,[rip+0x1ba5]        # 0x7ff60af43000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60af47170     140694722474352        r8  0x6d71f0           7172592              * rip    0x7ff60af4145b     <main+11>
  rbx 0x7ff60af47040     140694722474048        r9  0x6d3718           7157528                eflags 0x206              [ PF IF ]
* rcx 0x7ff60af43000     140694722457600        r10 0xc8182110271c     220005959477020        cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60af47040
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60af43000` goes into `rcx`. This is the address of `Text_Decimal`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff60af43000`. `rip` was `0x7ff60af41454` and is now `0x7ff60af4145b`. The instruction is 7 bytes long (`48 8d 0d a5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 22, line 56: `mov edx, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff60af4145b <main+11>:    mov    edx,0x41
(gdb) stepi
(gdb) info registers
  rax 0x7ff60af47170     140694722474352        r8  0x6d71f0           7172592              * rip    0x7ff60af41460     <main+16>
  rbx 0x7ff60af47040     140694722474048        r9  0x6d3718           7157528                eflags 0x206              [ PF IF ]
  rcx 0x7ff60af43000     140694722457600        r10 0xc8182110271c     220005959477020        cs     0x33               51
* rdx 0x41               65                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60af47040
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It puts the number 65 (in hex `0x41`) into `edx`. That fills 4 bytes. Before, `edx` held `0x6cdef0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6cdef0` and is now `0x41`. `rip` was `0x7ff60af4145b` and is now `0x7ff60af41460`. The instruction is 5 bytes long (`ba 41 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 22, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60af41460 <main+16>:    call   0x7ff60af42620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af41465     <main+21>
  rbx 0x7ff60af47040     140694722474048      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x00000000006d71f0    0x00000000006d3718
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60af47170` and is now `0xb`. `rcx` was `0x7ff60af43000` and is now `0x5ffdb0`. `rdx` was `0x41` and is now `0x10000`. `r8` was `0x6d71f0` and is now `0x7ffffffffffffffc`. `r9` was `0x6d3718` and is now `0x2042`. `r10` was `0xc8182110271c` and is now `0x5ffa7e`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff60af41460` and is now `0x7ff60af41465`. The instruction is 5 bytes long (`e8 bb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 22, line 58: `lea rcx, [Text_Wide]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60af41465 <main+21>:    lea    rcx,[rip+0x1ba1]        # 0x7ff60af4300d <Text_Wide>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af4146c     <main+28>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff60af4300d     140694722457613        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x00000000006d71f0    0x00000000006d3718
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60af4300d` goes into `rcx`. This is the address of `Text_Wide`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60af4300d`. `rip` was `0x7ff60af41465` and is now `0x7ff60af4146c`. The instruction is 7 bytes long (`48 8d 0d a1 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 22, line 59: `mov edx, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff60af4146c <main+28>:    mov    edx,0x41
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af41471     <main+33>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff60af4300d     140694722457613        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x41               65                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x00000000006d71f0    0x00000000006d3718
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It puts the number 65 (in hex `0x41`) into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x41`. `rip` was `0x7ff60af4146c` and is now `0x7ff60af41471`. The instruction is 5 bytes long (`ba 41 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 22, line 60: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60af41471 <main+33>:    call   0x7ff60af42620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af41476     <main+38>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xb` and is now `0xf`. `rcx` was `0x7ff60af4300d` and is now `0x5ffdb0`. `rdx` was `0x41` and is now `0x10000`. `rip` was `0x7ff60af41471` and is now `0x7ff60af41476`. The instruction is 5 bytes long (`e8 aa 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 22, line 61: `lea rcx, [Text_Left]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60af41476 <main+38>:    lea    rcx,[rip+0x1b9e]        # 0x7ff60af4301b <Text_Left>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af4147d     <main+45>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff60af4301b     140694722457627        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60af4301b` goes into `rcx`. This is the address of `Text_Left`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60af4301b`. `rip` was `0x7ff60af41476` and is now `0x7ff60af4147d`. The instruction is 7 bytes long (`48 8d 0d 9e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 22, line 62: `mov edx, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff60af4147d <main+45>:    mov    edx,0x41
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af41482     <main+50>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff60af4301b     140694722457627        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x41               65                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It puts the number 65 (in hex `0x41`) into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x41`. `rip` was `0x7ff60af4147d` and is now `0x7ff60af41482`. The instruction is 5 bytes long (`ba 41 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 22, line 63: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60af41482 <main+50>:    call   0x7ff60af42620 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af41487     <main+55>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff60af4301b` and is now `0x5ffdb0`. `rdx` was `0x41` and is now `0x10000`. `rip` was `0x7ff60af41482` and is now `0x7ff60af41487`. The instruction is 5 bytes long (`e8 99 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 22, line 64: `lea rcx, [Text_Zeros]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60af41487 <main+55>:    lea    rcx,[rip+0x1b9c]        # 0x7ff60af4302a <Text_Zeros>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af4148e     <main+62>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff60af4302a     140694722457642        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60af4302a` goes into `rcx`. This is the address of `Text_Zeros`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60af4302a`. `rip` was `0x7ff60af41487` and is now `0x7ff60af4148e`. The instruction is 7 bytes long (`48 8d 0d 9c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 22, line 65: `mov edx, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff60af4148e <main+62>:    mov    edx,0x41
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af41493     <main+67>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff60af4302a     140694722457642        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x41               65                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It puts the number 65 (in hex `0x41`) into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x41`. `rip` was `0x7ff60af4148e` and is now `0x7ff60af41493`. The instruction is 5 bytes long (`ba 41 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 22, line 66: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60af41493 <main+67>:    call   0x7ff60af42620 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af41498     <main+72>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff60af4302a` and is now `0x5ffdb0`. `rdx` was `0x41` and is now `0x10000`. `rip` was `0x7ff60af41493` and is now `0x7ff60af41498`. The instruction is 5 bytes long (`e8 88 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 22, line 67: `lea rcx, [Text_Hex]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60af41498 <main+72>:    lea    rcx,[rip+0x1b9a]        # 0x7ff60af43039 <Text_Hex>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af4149f     <main+79>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff60af43039     140694722457657        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60af43039` goes into `rcx`. This is the address of `Text_Hex`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60af43039`. `rip` was `0x7ff60af41498` and is now `0x7ff60af4149f`. The instruction is 7 bytes long (`48 8d 0d 9a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 22, line 68: `mov edx, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff60af4149f <main+79>:    mov    edx,0x41
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af414a4     <main+84>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff60af43039     140694722457657        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x41               65                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It puts the number 65 (in hex `0x41`) into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x41`. `rip` was `0x7ff60af4149f` and is now `0x7ff60af414a4`. The instruction is 5 bytes long (`ba 41 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 22, line 69: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60af414a4 <main+84>:    call   0x7ff60af42620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af414a9     <main+89>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf` and is now `0xb`. `rcx` was `0x7ff60af43039` and is now `0x5ffdb0`. `rdx` was `0x41` and is now `0x10000`. `rip` was `0x7ff60af414a4` and is now `0x7ff60af414a9`. The instruction is 5 bytes long (`e8 77 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 22, line 70: `lea rcx, [Text_Letter]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60af414a9 <main+89>:    lea    rcx,[rip+0x1b96]        # 0x7ff60af43046 <Text_Letter>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af414b0     <main+96>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff60af43046     140694722457670        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60af43046` goes into `rcx`. This is the address of `Text_Letter`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60af43046`. `rip` was `0x7ff60af414a9` and is now `0x7ff60af414b0`. The instruction is 7 bytes long (`48 8d 0d 96 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 22, line 71: `mov edx, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff60af414b0 <main+96>:    mov    edx,0x41
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af414b5     <main+101>
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff60af43046     140694722457670        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x41               65                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It puts the number 65 (in hex `0x41`) into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x41`. `rip` was `0x7ff60af414b0` and is now `0x7ff60af414b5`. The instruction is 5 bytes long (`ba 41 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 22, line 72: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60af414b5 <main+101>:    call   0x7ff60af42620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af414ba     <main.main_Pop_Regi…
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xb` and is now `0xa`. `rcx` was `0x7ff60af43046` and is now `0x5ffdb0`. `rdx` was `0x41` and is now `0x10000`. `r10` was `0x5ffa7e` and is now `0x5ff880`. `rip` was `0x7ff60af414b5` and is now `0x7ff60af414ba`. The instruction is 5 bytes long (`e8 66 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 22, line 74: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff60af414ba <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af414bc     <main.main_Pop_Regi…
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff60af410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x7ff60af414ba` and is now `0x7ff60af414bc`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 22, line 75: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff60af414bc <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af414c0     <main.main_Pop_Regi…
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff60af410c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff60af414d0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff60af414bc` and is now `0x7ff60af414c0`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 22, line 76: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff60af414c0 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60af410c9     <__tmainCRTStartup+…
  rbx 0x7ff60af47040     140694722474048        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff60af47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff60af414d0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff60af410c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff60af414c0` and is now `0x7ff60af410c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 f4 0a f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `direct.asm`: the source code

```nasm
;
; FILE: direct.asm
;
; DESCRIPTION:
; Writes text without any library.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern GetStdHandle                                             ; gives the number of the screen
extern WriteFile                                                ; writes bytes

global main                                                     ; let the linker see main

SCREEN                        equ -11                           ; name of the screen

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "Straight to the system.", 10                       ; no 0 at the end
Text_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks Windows itself to write.
;
; @details The system wants to know how many bytes there are.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; 32 bytes, place 5, a number, 8
.main_Write:
  mov       ecx, SCREEN                                         ; load the name of the screen
  call      GetStdHandle                                        ; get its number
  mov       rcx, rax                                            ; place 1: where to
  lea       rdx, [Text]                                         ; place 2: address of the text
  mov       r8d, Text_End-Text                                  ; place 3: how many bytes
  lea       r9, [rsp+40]                                        ; place 4: how many were written
  mov       qword [rsp+32], 0                                   ; place 5: nothing special
  call      WriteFile                                           ; write them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                           | **What it does**                                             |
| -------- | ---------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                      | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern GetStdHandle`              | `GetStdHandle` is not in this file. The linker finds it in a library. |
| 15       | `extern WriteFile`                 | `WriteFile` is not in this file. The linker finds it in a library. |
| 17       | `global main`                      | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `SCREEN equ -11`                   | It gives a number a name: `SCREEN` means `-11` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`                    | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Text:`                            | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 27       | `db "Straight to the system.", 10` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. |
| 28       | `Text_End:`                        | A name for the memory that follows. In the code, `Text_End` is the address of its first byte, and `[Text_End]` is what lies there. |
| 34       | `section .text`                    | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                            | The function `main` begins here. What it does: Asks Windows itself to write. |
| 45       | `.main_Push_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `sub rsp, 56`                      | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `.main_Write:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Write`. |
| 48       | `mov ecx, SCREEN`                  | It puts the number `SCREEN` (that is -11) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 49       | `call GetStdHandle`                | It calls the function `GetStdHandle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `GetStdHandle`. When `GetStdHandle` is done, its `ret` comes back to the next line. What `GetStdHandle` does: gives the number of the screen. |
| 50       | `mov rcx, rax`                     | It copies the number in `rax` into `rcx`. `rax` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 51       | `lea rdx, [Text]`                  | It works out the address of `Text` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 52       | `mov r8d, Text_End-Text`           | It puts the number `Text_End-Text` into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 53       | `lea r9, [rsp+40]`                 | It works out the address in `rsp` plus 40 and puts this address into `r9`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `mov qword [rsp+32], 0`            | It copies the number 0 into the memory at the address in `rsp` plus 32 (8 bytes). The old number there is gone. No flag changes. |
| 55       | `call WriteFile`                   | It calls the function `WriteFile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WriteFile`. When `WriteFile` is done, its `ret` comes back to the next line. What `WriteFile` does: writes bytes. |
| 56       | `.main_Pop_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 57       | `xor eax, eax`                     | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 58       | `add rsp, 56`                      | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 59       | `ret`                              | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `direct` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK040
PS> nasm -f win64 direct.asm
PS> gcc direct.obj -o direct.exe
PS> gdb -q .\direct.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff75a231450 in main ()
(gdb) x/i $rip
=> 0x7ff75a231450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 40 direct
```

#### Step 1 of 12, line 46: `sub rsp, 56`

*32 bytes, place 5, a number, 8*

```text
(gdb) x/i $rip
=> 0x7ff75a231450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff75a237170     140700345921904        r8  0x6e71a0           7238048              * rip    0x7ff75a231454     <main.main_Write>
  rbx 0x7ff75a237040     140700345921600        r9  0x6e3698           7222936                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb3f41df13fbf     197861055741887        cs     0x33               51
  rdx 0x6dded0           7200464                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6dded0           7200464                es     0x2b               43
  rbp 0x7ff75a237048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6dde50           7200336                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75a237040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75a237040
0x5ffe80:    0x0000000000000001    0x00007ff75a2310c9
(gdb) x/24xb 0x7ff75a233000
0x7ff75a233000 <__data_start__>:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x7ff75a233008 <__data_start__+8>:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x7ff75a233010 <__data_start__+16>:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff75a231450` and is now `0x7ff75a231454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 12, line 48: `mov ecx, SCREEN`

*load the name of the screen*

```text
(gdb) x/i $rip
=> 0x7ff75a231454 <main.main_Write>:    mov    ecx,0xfffffff5
(gdb) stepi
(gdb) info registers
  rax 0x7ff75a237170     140700345921904        r8  0x6e71a0           7238048              * rip    0x7ff75a231459     <main.main_Write+5>
  rbx 0x7ff75a237040     140700345921600        r9  0x6e3698           7222936                eflags 0x206              [ PF IF ]
* rcx 0xfffffff5         4294967285             r10 0xb3f41df13fbf     197861055741887        cs     0x33               51
  rdx 0x6dded0           7200464                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6dded0           7200464                es     0x2b               43
  rbp 0x7ff75a237048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6dde50           7200336                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75a237040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75a237040
0x5ffe80:    0x0000000000000001    0x00007ff75a2310c9
(gdb) x/24xb 0x7ff75a233000
0x7ff75a233000 <__data_start__>:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x7ff75a233008 <__data_start__+8>:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x7ff75a233010 <__data_start__+16>:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** It puts the number `0xfffffff5` into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0xfffffff5`. `rip` was `0x7ff75a231454` and is now `0x7ff75a231459`. The instruction is 5 bytes long (`b9 f5 ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 12, line 49: `call GetStdHandle`

*get its number*

```text
(gdb) x/i $rip
=> 0x7ff75a231459 <main.main_Write+5>:    call   0x7ff75a232820 <GetStdHandle>
(gdb) nexti
(gdb) info registers
* rax 0x380              896                    r8  0x6e71a0           7238048              * rip    0x7ff75a23145e     <main.main_Write+10>
  rbx 0x7ff75a237040     140700345921600        r9  0x6e3698           7222936              * eflags 0x202              [ IF ]
* rcx 0x6d95b0           7181744                r10 0xb3f41df13fbf     197861055741887        cs     0x33               51
  rdx 0x6dded0           7200464                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6dded0           7200464                es     0x2b               43
  rbp 0x7ff75a237048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6dde50           7200336                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75a237040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75a237040
0x5ffe80:    0x0000000000000001    0x00007ff75a2310c9
(gdb) x/24xb 0x7ff75a233000
0x7ff75a233000 <__data_start__>:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x7ff75a233008 <__data_start__+8>:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x7ff75a233010 <__data_start__+16>:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** It calls a function that we did not write: `GetStdHandle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 896 (in hex `0x380`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff75a237170` and is now `0x380`. `rcx` was `0xfffffff5` and is now `0x6d95b0`. `rip` was `0x7ff75a231459` and is now `0x7ff75a23145e`. The instruction is 5 bytes long (`e8 c2 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 12, line 50: `mov rcx, rax`

*place 1: where to*

```text
(gdb) x/i $rip
=> 0x7ff75a23145e <main.main_Write+10>:    mov    rcx,rax
(gdb) stepi
(gdb) info registers
  rax 0x380              896                    r8  0x6e71a0           7238048              * rip    0x7ff75a231461     <main.main_Write+13>
  rbx 0x7ff75a237040     140700345921600        r9  0x6e3698           7222936                eflags 0x202              [ IF ]
* rcx 0x380              896                    r10 0xb3f41df13fbf     197861055741887        cs     0x33               51
  rdx 0x6dded0           7200464                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6dded0           7200464                es     0x2b               43
  rbp 0x7ff75a237048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6dde50           7200336                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75a237040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75a237040
0x5ffe80:    0x0000000000000001    0x00007ff75a2310c9
(gdb) x/24xb 0x7ff75a233000
0x7ff75a233000 <__data_start__>:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x7ff75a233008 <__data_start__+8>:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x7ff75a233010 <__data_start__+16>:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** It copies 8 bytes from `rax` into `rcx`. The number is 896 (in hex `0x380`). Before, `rcx` held `0x6d95b0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x6d95b0` and is now `0x380`. `rip` was `0x7ff75a23145e` and is now `0x7ff75a231461`. The instruction is 3 bytes long (`48 89 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 12, line 51: `lea rdx, [Text]`

*place 2: address of the text*

```text
(gdb) x/i $rip
=> 0x7ff75a231461 <main.main_Write+13>:    lea    rdx,[rip+0x1b98]        # 0x7ff75a233000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x380              896                    r8  0x6e71a0           7238048              * rip    0x7ff75a231468     <main.main_Write+20>
  rbx 0x7ff75a237040     140700345921600        r9  0x6e3698           7222936                eflags 0x202              [ IF ]
  rcx 0x380              896                    r10 0xb3f41df13fbf     197861055741887        cs     0x33               51
* rdx 0x7ff75a233000     140700345905152        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6dded0           7200464                es     0x2b               43
  rbp 0x7ff75a237048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6dde50           7200336                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75a237040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75a237040
0x5ffe80:    0x0000000000000001    0x00007ff75a2310c9
(gdb) x/24xb 0x7ff75a233000
0x7ff75a233000 <__data_start__>:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x7ff75a233008 <__data_start__+8>:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x7ff75a233010 <__data_start__+16>:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff75a233000` goes into `rdx`. This is the address of `Text`.
- **Registers:**  `rdx` was `0x6dded0` and is now `0x7ff75a233000`. `rip` was `0x7ff75a231461` and is now `0x7ff75a231468`. The instruction is 7 bytes long (`48 8d 15 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 12, line 52: `mov r8d, Text_End-Text`

*place 3: how many bytes*

```text
(gdb) x/i $rip
=> 0x7ff75a231468 <main.main_Write+20>:    mov    r8d,0x18
(gdb) stepi
(gdb) info registers
  rax 0x380              896                  * r8  0x18               24                   * rip    0x7ff75a23146e     <main.main_Write+26>
  rbx 0x7ff75a237040     140700345921600        r9  0x6e3698           7222936                eflags 0x202              [ IF ]
  rcx 0x380              896                    r10 0xb3f41df13fbf     197861055741887        cs     0x33               51
  rdx 0x7ff75a233000     140700345905152        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6dded0           7200464                es     0x2b               43
  rbp 0x7ff75a237048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6dde50           7200336                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75a237040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75a237040
0x5ffe80:    0x0000000000000001    0x00007ff75a2310c9
(gdb) x/24xb 0x7ff75a233000
0x7ff75a233000 <__data_start__>:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x7ff75a233008 <__data_start__+8>:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x7ff75a233010 <__data_start__+16>:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** It puts the number 24 (in hex `0x18`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x6e71a0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x6e71a0` and is now `0x18`. `rip` was `0x7ff75a231468` and is now `0x7ff75a23146e`. The instruction is 6 bytes long (`41 b8 18 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 12, line 53: `lea r9, [rsp+40]`

*place 4: how many were written*

```text
(gdb) x/i $rip
=> 0x7ff75a23146e <main.main_Write+26>:    lea    r9,[rsp+0x28]
(gdb) stepi
(gdb) info registers
  rax 0x380              896                    r8  0x18               24                   * rip    0x7ff75a231473     <main.main_Write+31>
  rbx 0x7ff75a237040     140700345921600      * r9  0x5ffe78           6291064                eflags 0x202              [ IF ]
  rcx 0x380              896                    r10 0xb3f41df13fbf     197861055741887        cs     0x33               51
  rdx 0x7ff75a233000     140700345905152        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6dded0           7200464                es     0x2b               43
  rbp 0x7ff75a237048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6dde50           7200336                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75a237040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75a237040
0x5ffe80:    0x0000000000000001    0x00007ff75a2310c9
(gdb) x/24xb 0x7ff75a233000
0x7ff75a233000 <__data_start__>:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x7ff75a233008 <__data_start__+8>:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x7ff75a233010 <__data_start__+16>:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rsp` holds 6291024 (in hex `0x5ffe50`). The result 6291064 (in hex `0x5ffe78`) goes into `r9`.
- **Registers:**  `r9` was `0x6e3698` and is now `0x5ffe78`. `rip` was `0x7ff75a23146e` and is now `0x7ff75a231473`. The instruction is 5 bytes long (`4c 8d 4c 24 28`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 12, line 54: `mov qword [rsp+32], 0`

*place 5: nothing special*

```text
(gdb) x/i $rip
=> 0x7ff75a231473 <main.main_Write+31>:    mov    QWORD PTR [rsp+0x20],0x0
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0xa0    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x380              896                    r8  0x18               24                   * rip    0x7ff75a23147c     <main.main_Write+40>
  rbx 0x7ff75a237040     140700345921600        r9  0x5ffe78           6291064                eflags 0x202              [ IF ]
  rcx 0x380              896                    r10 0xb3f41df13fbf     197861055741887        cs     0x33               51
  rdx 0x7ff75a233000     140700345905152        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6dded0           7200464                es     0x2b               43
  rbp 0x7ff75a237048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6dde50           7200336                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75a237040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff75a237040
0x5ffe80:    0x0000000000000001    0x00007ff75a2310c9
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/24xb 0x7ff75a233000
0x7ff75a233000 <__data_start__>:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x7ff75a233008 <__data_start__+8>:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x7ff75a233010 <__data_start__+16>:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0` into the memory at `[rsp+32]`. That fills 8 bytes. Before, the memory at `[rsp+32]` held `0x5ffea0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff75a231473` and is now `0x7ff75a23147c`. The instruction is 9 bytes long (`48 c7 44 24 20 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `a0 fe 5f 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 9 of 12, line 55: `call WriteFile`

*write them*

```text
(gdb) x/i $rip
=> 0x7ff75a23147c <main.main_Write+40>:    call   0x7ff75a2327e0 <WriteFile>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffdd8           6290904              * rip    0x7ff75a231481     <main.main_Pop_Regi…
  rbx 0x7ff75a237040     140700345921600      * r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x0                0                    * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6dded0           7200464                es     0x2b               43
  rbp 0x7ff75a237048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6dde50           7200336                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75a237040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe78
0x5ffe70:    0x0000000000000000    0x00007ff700000018
0x5ffe80:    0x0000000000000001    0x00007ff75a2310c9
(gdb) x/24xb 0x7ff75a233000
0x7ff75a233000 <__data_start__>:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x7ff75a233008 <__data_start__+8>:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x7ff75a233010 <__data_start__+16>:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** It calls a function that we did not write: `WriteFile`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x380` and is now `0x1`. `rcx` was `0x380` and is now `0x0`. `rdx` was `0x7ff75a233000` and is now `0x0`. `r8` was `0x18` and is now `0x5ffdd8`. `r9` was `0x5ffe78` and is now `0x0`. `r10` was `0xb3f41df13fbf` and is now `0x0`. `r11` was `0x5ffe88` and is now `0x246`. `rip` was `0x7ff75a23147c` and is now `0x7ff75a231481`. The instruction is 5 bytes long (`e8 5f 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 12, line 57: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff75a231481 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x5ffdd8           6290904              * rip    0x7ff75a231483     <main.main_Pop_Regi…
  rbx 0x7ff75a237040     140700345921600        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6dded0           7200464                es     0x2b               43
  rbp 0x7ff75a237048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6dde50           7200336                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75a237040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe78
0x5ffe70:    0x0000000000000000    0x00007ff700000018
0x5ffe80:    0x0000000000000001    0x00007ff75a2310c9
(gdb) x/24xb 0x7ff75a233000
0x7ff75a233000 <__data_start__>:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x7ff75a233008 <__data_start__+8>:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x7ff75a233010 <__data_start__+16>:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff75a231481` and is now `0x7ff75a231483`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 12, line 58: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff75a231483 <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffdd8           6290904              * rip    0x7ff75a231487     <main.main_Pop_Regi…
  rbx 0x7ff75a237040     140700345921600        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6dded0           7200464                es     0x2b               43
  rbp 0x7ff75a237048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6dde50           7200336                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff75a2310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff75a231490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/24xb 0x7ff75a233000
0x7ff75a233000 <__data_start__>:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x7ff75a233008 <__data_start__+8>:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x7ff75a233010 <__data_start__+16>:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff75a231483` and is now `0x7ff75a231487`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 12 of 12, line 59: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff75a231487 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffdd8           6290904              * rip    0x7ff75a2310c9     <__tmainCRTStartup+…
  rbx 0x7ff75a237040     140700345921600        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6dded0           7200464                es     0x2b               43
  rbp 0x7ff75a237048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6dde50           7200336                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff75a231490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/24xb 0x7ff75a233000
0x7ff75a233000 <__data_start__>:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x7ff75a233008 <__data_start__+8>:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x7ff75a233010 <__data_start__+16>:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff75a2310c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff75a231487` and is now `0x7ff75a2310c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 23 5a f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `colors.asm`: the source code

```nasm
;
; FILE: colors.asm
;
; DESCRIPTION:
; Writes in red, green and blue.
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
Text:
  db        27, "[31mred ", 27, "[32mgreen ", 27, "[34mblue"    ; three colors
  db        27, "[0m normal", 10, 0                             ; back to normal

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a text with secret signs in it.
;
; @details Byte 27 tells the terminal that an order follows.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                              | **What it does**                                             |
| -------- | ----------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                         | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                                       | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                         | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                       | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                                               | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db 27, "[31mred ", 27, "[32mgreen ", 27, "[34mblue"` | It writes text into memory. `db` means 1 byte for each letter. |
| 25       | `db 27, "[0m normal", 10, 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 31       | `section .text`                                       | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 41       | `main:`                                               | The function `main` begins here. What it does: Shows a text with secret signs in it. |
| 42       | `.main_Push_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 43       | `sub rsp, 40`                                         | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 44       | `lea rcx, [Text]`                                     | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 45       | `call printf`                                         | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 46       | `.main_Pop_Registers:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 47       | `xor eax, eax`                                        | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 48       | `add rsp, 40`                                         | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 49       | `ret`                                                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `colors` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK040
PS> nasm -f win64 colors.asm
PS> gcc colors.obj -o colors.exe
PS> gdb -q .\colors.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff739561450 in main ()
(gdb) x/i $rip
=> 0x7ff739561450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 40 colors
```

#### Step 1 of 6, line 43: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff739561450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff739567170     140699795616112        r8  0x6871a0           6844832              * rip    0x7ff739561454     <main+4>
  rbx 0x7ff739567040     140699795615808        r9  0x683698           6829720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xa7819a494de0     184175081115104        cs     0x33               51
  rdx 0x67ded0           6807248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff739567048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff739567040
0x5ffe80:    0x0000000000000001    0x00007ff7395610c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/42xb 0x7ff739563000
0x7ff739563000 <__data_start__>:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x7ff739563008 <__data_start__+8>:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x7ff739563010 <__data_start__+16>:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x7ff739563018 <__data_start__+24>:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x7ff739563020 <__data_start__+32>:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x7ff739563028 <__data_start__+40>:    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff739561450` and is now `0x7ff739561454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 6, line 44: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff739561454 <main+4>:    lea    rcx,[rip+0x1ba5]        # 0x7ff739563000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff739567170     140699795616112        r8  0x6871a0           6844832              * rip    0x7ff73956145b     <main+11>
  rbx 0x7ff739567040     140699795615808        r9  0x683698           6829720                eflags 0x206              [ PF IF ]
* rcx 0x7ff739563000     140699795599360        r10 0xa7819a494de0     184175081115104        cs     0x33               51
  rdx 0x67ded0           6807248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff739567048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff739567040
0x5ffe80:    0x0000000000000001    0x00007ff7395610c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/42xb 0x7ff739563000
0x7ff739563000 <__data_start__>:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x7ff739563008 <__data_start__+8>:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x7ff739563010 <__data_start__+16>:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x7ff739563018 <__data_start__+24>:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x7ff739563020 <__data_start__+32>:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x7ff739563028 <__data_start__+40>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff739563000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff739563000`. `rip` was `0x7ff739561454` and is now `0x7ff73956145b`. The instruction is 7 bytes long (`48 8d 0d a5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 6, line 45: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff73956145b <main+11>:    call   0x7ff7395625c0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x29               41                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff739561460     <main.main_Pop_Regi…
  rbx 0x7ff739567040     140699795615808      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff739567048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000067ded0
0x5ffe70:    0x00000000006871a0    0x0000000000683698
0x5ffe80:    0x0000000000000001    0x00007ff7395610c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/42xb 0x7ff739563000
0x7ff739563000 <__data_start__>:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x7ff739563008 <__data_start__+8>:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x7ff739563010 <__data_start__+16>:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x7ff739563018 <__data_start__+24>:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x7ff739563020 <__data_start__+32>:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x7ff739563028 <__data_start__+40>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 41 (in hex `0x29`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff739567170` and is now `0x29`. `rcx` was `0x7ff739563000` and is now `0x5ffdb0`. `rdx` was `0x67ded0` and is now `0x10000`. `r8` was `0x6871a0` and is now `0x7ffffffffffffffc`. `r9` was `0x683698` and is now `0x2042`. `r10` was `0xa7819a494de0` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff73956145b` and is now `0x7ff739561460`. The instruction is 5 bytes long (`e8 60 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 6, line 47: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff739561460 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff739561462     <main.main_Pop_Regi…
  rbx 0x7ff739567040     140699795615808        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff739567048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000067ded0
0x5ffe70:    0x00000000006871a0    0x0000000000683698
0x5ffe80:    0x0000000000000001    0x00007ff7395610c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/42xb 0x7ff739563000
0x7ff739563000 <__data_start__>:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x7ff739563008 <__data_start__+8>:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x7ff739563010 <__data_start__+16>:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x7ff739563018 <__data_start__+24>:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x7ff739563020 <__data_start__+32>:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x7ff739563028 <__data_start__+40>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 41 (in hex `0x29`).
- **Registers:**  `rax` was `0x29` and is now `0x0`. `rip` was `0x7ff739561460` and is now `0x7ff739561462`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 6, line 48: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff739561462 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff739561466     <main.main_Pop_Regi…
  rbx 0x7ff739567040     140699795615808        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff739567048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7395610c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff739561470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/42xb 0x7ff739563000
0x7ff739563000 <__data_start__>:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x7ff739563008 <__data_start__+8>:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x7ff739563010 <__data_start__+16>:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x7ff739563018 <__data_start__+24>:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x7ff739563020 <__data_start__+32>:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x7ff739563028 <__data_start__+40>:    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff739561462` and is now `0x7ff739561466`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 6 of 6, line 49: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff739561466 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7395610c9     <__tmainCRTStartup+…
  rbx 0x7ff739567040     140699795615808        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff739567048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff739561470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/42xb 0x7ff739563000
0x7ff739563000 <__data_start__>:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x7ff739563008 <__data_start__+8>:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x7ff739563010 <__data_start__+16>:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x7ff739563018 <__data_start__+24>:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x7ff739563020 <__data_start__+32>:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x7ff739563028 <__data_start__+40>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7395610c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff739561466` and is now `0x7ff7395610c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 56 39 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `length.asm`: the source code

```nasm
;
; FILE: length.asm
;
; DESCRIPTION:
; Counts letters and draws a line of the same length.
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
Title:
  db        "ASSEMBLER FROM ZERO", 0                            ; title to show
Text:
  db        "%s", 10, 0                                         ; line for a text

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the letters of a text.
;
; @details It walks until it finds the 0 at the end.
;
; @param   rcx  address of the text
; @retval  eax  how many letters
;
Length:
.Length_Start:
  xor       eax, eax                                            ; no letter is counted yet
.Length_Next:
  cmp       byte [rcx+rax], 0                                   ; is this the end?
  je        .Length_Done                                        ; yes, stop
  inc       eax                                                 ; count the letter
  jmp       .Length_Next                                        ; look at the next one
.Length_Done:
  ret                                                           ; return to caller

;
; @brief   Shows a title with a line below it.
;
; @details The line always fits, even if you change the title.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Title:
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Title]                                        ; load address of the title
  call      printf                                              ; show it
.main_Count:
  lea       rcx, [Title]                                        ; load address of the title
  call      Length                                              ; count its letters
  mov       ebx, eax                                            ; keep the count
.main_Line:
  mov       ecx, '='                                            ; load the letter
  call      putchar                                             ; draw one piece
  dec       ebx                                                 ; one piece less
  jnz       .main_Line                                          ; repeat for the whole length
.main_End:
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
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
| 15       | `extern putchar`              | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                 | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 23       | `section .data`               | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 24       | `Title:`                      | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 25       | `db "ASSEMBLER FROM ZERO", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 26       | `Text:`                       | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 27       | `db "%s", 10, 0`              | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 33       | `section .text`               | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 43       | `Length:`                     | The function `Length` begins here. What it does: Counts the letters of a text. |
| 44       | `.Length_Start:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Length_Start`. |
| 45       | `xor eax, eax`                | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 46       | `.Length_Next:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Length_Next`. |
| 47       | `cmp byte [rcx+rax], 0`       | It compares the number in memory at the address in `rcx` plus `rax` (1 byte) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 48       | `je .Length_Done`             | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Length_Done`. If no, it simply goes on with the next line. |
| 49       | `inc eax`                     | It adds 1 to `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 50       | `jmp .Length_Next`            | It jumps to `.Length_Next`, always, without a question. The program goes on there. No flag changes. |
| 51       | `.Length_Done:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Length_Done`. |
| 52       | `ret`                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 62       | `main:`                       | The function `main` begins here. What it does: Shows a title with a line below it. |
| 63       | `.main_Push_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 64       | `push rbx`                    | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 65       | `sub rsp, 32`                 | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 66       | `.main_Title:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Title`. |
| 67       | `lea rcx, [Text]`             | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `lea rdx, [Title]`            | It works out the address of `Title` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `call printf`                 | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 70       | `.main_Count:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Count`. |
| 71       | `lea rcx, [Title]`            | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 72       | `call Length`                 | It calls the function `Length`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Length`. When `Length` is done, its `ret` comes back to the next line. What `Length` does: Counts the letters of a text. |
| 73       | `mov ebx, eax`                | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 74       | `.main_Line:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Line`. |
| 75       | `mov ecx, '='`                | It puts the letter = (code 61) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 76       | `call putchar`                | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 77       | `dec ebx`                     | It subtracts 1 from `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 78       | `jnz .main_Line`              | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Line`. If no, it simply goes on with the next line. |
| 79       | `.main_End:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_End`. |
| 80       | `mov ecx, 10`                 | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 81       | `call putchar`                | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 82       | `.main_Pop_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 83       | `xor eax, eax`                | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 84       | `add rsp, 32`                 | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 85       | `pop rbx`                     | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 86       | `ret`                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `length` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK040
PS> nasm -f win64 length.asm
PS> gcc length.obj -o length.exe
PS> gdb -q .\length.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7264f145d in main ()
(gdb) x/i $rip
=> 0x7ff7264f145d <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 40 length
```

#### Step 1 of 170, line 64: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7264f145d <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7264f7170     140699476390256        r8  0x8071e0           8417760              * rip    0x7ff7264f145e     <main+1>
  rbx 0x7ff7264f7040     140699476389952        r9  0x8036f8           8402680                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1d653a477c2b     32320606665771         cs     0x33               51
  rdx 0x7fdef0           8380144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7264f14b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7264f7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7264f145d` and is now `0x7ff7264f145e`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 4f 26 f7 7f 00 00`. As a number that is `0x7ff7264f7040`.

#### Step 2 of 170, line 65: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7264f145e <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7264f7170     140699476390256        r8  0x8071e0           8417760              * rip    0x7ff7264f1462     <main.main_Title>
  rbx 0x7ff7264f7040     140699476389952        r9  0x8036f8           8402680                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1d653a477c2b     32320606665771         cs     0x33               51
  rdx 0x7fdef0           8380144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7264f7040
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff7264f145e` and is now `0x7ff7264f1462`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 170, line 67: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7264f1462 <main.main_Title>:    lea    rcx,[rip+0x1bab]        # 0x7ff7264f3014 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7264f7170     140699476390256        r8  0x8071e0           8417760              * rip    0x7ff7264f1469     <main.main_Title+7>
  rbx 0x7ff7264f7040     140699476389952        r9  0x8036f8           8402680                eflags 0x206              [ PF IF ]
* rcx 0x7ff7264f3014     140699476373524        r10 0x1d653a477c2b     32320606665771         cs     0x33               51
  rdx 0x7fdef0           8380144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7264f7040
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7264f3014` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7264f3014`. `rip` was `0x7ff7264f1462` and is now `0x7ff7264f1469`. The instruction is 7 bytes long (`48 8d 0d ab 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 170, line 68: `lea rdx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff7264f1469 <main.main_Title+7>:    lea    rdx,[rip+0x1b90]        # 0x7ff7264f3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7264f7170     140699476390256        r8  0x8071e0           8417760              * rip    0x7ff7264f1470     <main.main_Title+14>
  rbx 0x7ff7264f7040     140699476389952        r9  0x8036f8           8402680                eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3014     140699476373524        r10 0x1d653a477c2b     32320606665771         cs     0x33               51
* rdx 0x7ff7264f3000     140699476373504        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7264f7040
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7264f3000` goes into `rdx`. This is the address of `Title`.
- **Registers:**  `rdx` was `0x7fdef0` and is now `0x7ff7264f3000`. `rip` was `0x7ff7264f1469` and is now `0x7ff7264f1470`. The instruction is 7 bytes long (`48 8d 15 90 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 170, line 69: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7264f1470 <main.main_Title+14>:    call   0x7ff7264f2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1475     <main.main_Count>
  rbx 0x7ff7264f7040     140699476389952      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7264f7170` and is now `0x14`. `rcx` was `0x7ff7264f3014` and is now `0x5ffdb0`. `rdx` was `0x7ff7264f3000` and is now `0x10000`. `r8` was `0x8071e0` and is now `0x7ffffffffffffffc`. `r9` was `0x8036f8` and is now `0x2042`. `r10` was `0x1d653a477c2b` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7264f1470` and is now `0x7ff7264f1475`. The instruction is 5 bytes long (`e8 8b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 170, line 71: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff7264f1475 <main.main_Count>:    lea    rcx,[rip+0x1b84]        # 0x7ff7264f3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f147c     <main.main_Count+7>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7264f3000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7264f3000`. `rip` was `0x7ff7264f1475` and is now `0x7ff7264f147c`. The instruction is 7 bytes long (`48 8d 0d 84 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 170, line 72: `call Length`

*count its letters*

```text
(gdb) x/i $rip
=> 0x7ff7264f147c <main.main_Count+7>:    call   0x7ff7264f1450 <Length.Length_Start>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1450     <Length.Length_Star…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7264f1481`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Length`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7264f147c` and is now `0x7ff7264f1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `81 14 4f 26 f7 7f 00 00`. As a number that is `0x7ff7264f1481`.

#### Step 8 of 170, line 45: `xor eax, eax`

*no letter is counted yet*

```text
(gdb) x/i $rip
=> 0x7ff7264f1450 <Length.Length_Start>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x7ff7264f1450` and is now `0x7ff7264f1452`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds `0`. It calculates `rcx+rax` and gets `0x7ff7264f3000`. That is the place that we call `Title`. `cmp` compares the memory at `[rcx+rax]`, which holds 65 (in hex `0x41`), with the number `0`. Secretly it subtracts: 65 − 0 = 65. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3000` (`Title`): `41`. The lowest byte stands first. Reading does not change them.

#### Step 10 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3001
0x7ff7264f3001 <__data_start__+1>:    0x53
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3001
0x7ff7264f3001 <__data_start__+1>:    0x53
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds `1`. It calculates `rcx+rax` and gets `0x7ff7264f3001`. That is the place that we call `Title+1`. `cmp` compares the memory at `[rcx+rax]`, which holds 83 (in hex `0x53`), with the number `0`. Secretly it subtracts: 83 − 0 = 83. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3001` (`Title+1`): `53`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rax` was `0x1` and is now `0x2`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3002
0x7ff7264f3002 <__data_start__+2>:    0x53
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3002
0x7ff7264f3002 <__data_start__+2>:    0x53
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds `2`. It calculates `rcx+rax` and gets `0x7ff7264f3002`. That is the place that we call `Title+2`. `cmp` compares the memory at `[rcx+rax]`, which holds 83 (in hex `0x53`), with the number `0`. Secretly it subtracts: 83 − 0 = 83. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3002` (`Title+2`): `53`. The lowest byte stands first. Reading does not change them.

#### Step 18 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rax` was `0x2` and is now `0x3`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3003
0x7ff7264f3003 <__data_start__+3>:    0x45
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3003
0x7ff7264f3003 <__data_start__+3>:    0x45
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds `3`. It calculates `rcx+rax` and gets `0x7ff7264f3003`. That is the place that we call `Title+3`. `cmp` compares the memory at `[rcx+rax]`, which holds 69 (in hex `0x45`), with the number `0`. Secretly it subtracts: 69 − 0 = 69. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3003` (`Title+3`): `45`. The lowest byte stands first. Reading does not change them.

#### Step 22 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rax` was `0x3` and is now `0x4`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3004
0x7ff7264f3004 <__data_start__+4>:    0x4d
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3004
0x7ff7264f3004 <__data_start__+4>:    0x4d
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds `4`. It calculates `rcx+rax` and gets `0x7ff7264f3004`. That is the place that we call `Title+4`. `cmp` compares the memory at `[rcx+rax]`, which holds 77 (in hex `0x4d`), with the number `0`. Secretly it subtracts: 77 − 0 = 77. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3004` (`Title+4`): `4d`. The lowest byte stands first. Reading does not change them.

#### Step 26 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `rax` was `0x4` and is now `0x5`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3005
0x7ff7264f3005 <__data_start__+5>:    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3005
0x7ff7264f3005 <__data_start__+5>:    0x42
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds `5`. It calculates `rcx+rax` and gets `0x7ff7264f3005`. That is the place that we call `Title+5`. `cmp` compares the memory at `[rcx+rax]`, which holds 66 (in hex `0x42`), with the number `0`. Secretly it subtracts: 66 − 0 = 66. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3005` (`Title+5`): `42`. The lowest byte stands first. Reading does not change them.

#### Step 30 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `rax` was `0x5` and is now `0x6`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3006
0x7ff7264f3006 <__data_start__+6>:    0x4c
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3006
0x7ff7264f3006 <__data_start__+6>:    0x4c
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds `6`. It calculates `rcx+rax` and gets `0x7ff7264f3006`. That is the place that we call `Title+6`. `cmp` compares the memory at `[rcx+rax]`, which holds 76 (in hex `0x4c`), with the number `0`. Secretly it subtracts: 76 − 0 = 76. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3006` (`Title+6`): `4c`. The lowest byte stands first. Reading does not change them.

#### Step 34 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `6`. `inc` adds 1, and now it holds `7`.
- **Registers:**  `rax` was `0x6` and is now `0x7`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3007
0x7ff7264f3007 <__data_start__+7>:    0x45
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3007
0x7ff7264f3007 <__data_start__+7>:    0x45
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds `7`. It calculates `rcx+rax` and gets `0x7ff7264f3007`. That is the place that we call `Title+7`. `cmp` compares the memory at `[rcx+rax]`, which holds 69 (in hex `0x45`), with the number `0`. Secretly it subtracts: 69 − 0 = 69. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3007` (`Title+7`): `45`. The lowest byte stands first. Reading does not change them.

#### Step 38 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `7`. `inc` adds 1, and now it holds `8`.
- **Registers:**  `rax` was `0x7` and is now `0x8`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3008
0x7ff7264f3008 <__data_start__+8>:    0x52
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3008
0x7ff7264f3008 <__data_start__+8>:    0x52
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds `8`. It calculates `rcx+rax` and gets `0x7ff7264f3008`. That is the place that we call `Title+8`. `cmp` compares the memory at `[rcx+rax]`, which holds 82 (in hex `0x52`), with the number `0`. Secretly it subtracts: 82 − 0 = 82. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3008` (`Title+8`): `52`. The lowest byte stands first. Reading does not change them.

#### Step 42 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `8`. `inc` adds 1, and now it holds `9`.
- **Registers:**  `rax` was `0x8` and is now `0x9`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3009
0x7ff7264f3009 <__data_start__+9>:    0x20
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3009
0x7ff7264f3009 <__data_start__+9>:    0x20
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds `9`. It calculates `rcx+rax` and gets `0x7ff7264f3009`. That is the place that we call `Title+9`. `cmp` compares the memory at `[rcx+rax]`, which holds 32 (in hex `0x20`), with the number `0`. Secretly it subtracts: 32 − 0 = 32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3009` (`Title+9`): `20`. The lowest byte stands first. Reading does not change them.

#### Step 46 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `9`. `inc` adds 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `rax` was `0x9` and is now `0xa`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f300a
0x7ff7264f300a <__data_start__+10>:    0x46
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f300a
0x7ff7264f300a <__data_start__+10>:    0x46
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds 10 (in hex `0xa`). It calculates `rcx+rax` and gets `0x7ff7264f300a`. That is the place that we call `Title+10`. `cmp` compares the memory at `[rcx+rax]`, which holds 70 (in hex `0x46`), with the number `0`. Secretly it subtracts: 70 − 0 = 70. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f300a` (`Title+10`): `46`. The lowest byte stands first. Reading does not change them.

#### Step 50 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 10 (in hex `0xa`). `inc` adds 1, and now it holds 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xa` and is now `0xb`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f300b
0x7ff7264f300b <__data_start__+11>:    0x52
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f300b
0x7ff7264f300b <__data_start__+11>:    0x52
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds 11 (in hex `0xb`). It calculates `rcx+rax` and gets `0x7ff7264f300b`. That is the place that we call `Title+11`. `cmp` compares the memory at `[rcx+rax]`, which holds 82 (in hex `0x52`), with the number `0`. Secretly it subtracts: 82 − 0 = 82. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f300b` (`Title+11`): `52`. The lowest byte stands first. Reading does not change them.

#### Step 54 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xc                12                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 11 (in hex `0xb`). `inc` adds 1, and now it holds 12 (in hex `0xc`).
- **Registers:**  `rax` was `0xb` and is now `0xc`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f300c
0x7ff7264f300c <__data_start__+12>:    0x4f
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f300c
0x7ff7264f300c <__data_start__+12>:    0x4f
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds 12 (in hex `0xc`). It calculates `rcx+rax` and gets `0x7ff7264f300c`. That is the place that we call `Title+12`. `cmp` compares the memory at `[rcx+rax]`, which holds 79 (in hex `0x4f`), with the number `0`. Secretly it subtracts: 79 − 0 = 79. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f300c` (`Title+12`): `4f`. The lowest byte stands first. Reading does not change them.

#### Step 58 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 12 (in hex `0xc`). `inc` adds 1, and now it holds 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xc` and is now `0xd`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f300d
0x7ff7264f300d <__data_start__+13>:    0x4d
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f300d
0x7ff7264f300d <__data_start__+13>:    0x4d
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds 13 (in hex `0xd`). It calculates `rcx+rax` and gets `0x7ff7264f300d`. That is the place that we call `Title+13`. `cmp` compares the memory at `[rcx+rax]`, which holds 77 (in hex `0x4d`), with the number `0`. Secretly it subtracts: 77 − 0 = 77. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f300d` (`Title+13`): `4d`. The lowest byte stands first. Reading does not change them.

#### Step 62 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 13 (in hex `0xd`). `inc` adds 1, and now it holds 14 (in hex `0xe`).
- **Registers:**  `rax` was `0xd` and is now `0xe`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f300e
0x7ff7264f300e <__data_start__+14>:    0x20
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f300e
0x7ff7264f300e <__data_start__+14>:    0x20
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds 14 (in hex `0xe`). It calculates `rcx+rax` and gets `0x7ff7264f300e`. That is the place that we call `Title+14`. `cmp` compares the memory at `[rcx+rax]`, which holds 32 (in hex `0x20`), with the number `0`. Secretly it subtracts: 32 − 0 = 32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f300e` (`Title+14`): `20`. The lowest byte stands first. Reading does not change them.

#### Step 66 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 14 (in hex `0xe`). `inc` adds 1, and now it holds 15 (in hex `0xf`).
- **Registers:**  `rax` was `0xe` and is now `0xf`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f300f
0x7ff7264f300f <__data_start__+15>:    0x5a
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f300f
0x7ff7264f300f <__data_start__+15>:    0x5a
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds 15 (in hex `0xf`). It calculates `rcx+rax` and gets `0x7ff7264f300f`. That is the place that we call `Title+15`. `cmp` compares the memory at `[rcx+rax]`, which holds 90 (in hex `0x5a`), with the number `0`. Secretly it subtracts: 90 − 0 = 90. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f300f` (`Title+15`): `5a`. The lowest byte stands first. Reading does not change them.

#### Step 70 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x212              [ AF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 15 (in hex `0xf`). `inc` adds 1, and now it holds 16 (in hex `0x10`).
- **Registers:**  `rax` was `0xf` and is now `0x10`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x212              [ AF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3010
0x7ff7264f3010 <__data_start__+16>:    0x45
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3010
0x7ff7264f3010 <__data_start__+16>:    0x45
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds 16 (in hex `0x10`). It calculates `rcx+rax` and gets `0x7ff7264f3010`. That is the place that we call `Title+16`. `cmp` compares the memory at `[rcx+rax]`, which holds 69 (in hex `0x45`), with the number `0`. Secretly it subtracts: 69 − 0 = 69. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3010` (`Title+16`): `45`. The lowest byte stands first. Reading does not change them.

#### Step 74 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x11               17                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 16 (in hex `0x10`). `inc` adds 1, and now it holds 17 (in hex `0x11`).
- **Registers:**  `rax` was `0x10` and is now `0x11`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x11               17                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3011
0x7ff7264f3011 <__data_start__+17>:    0x52
(gdb) stepi
(gdb) info registers
  rax 0x11               17                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3011
0x7ff7264f3011 <__data_start__+17>:    0x52
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds 17 (in hex `0x11`). It calculates `rcx+rax` and gets `0x7ff7264f3011`. That is the place that we call `Title+17`. `cmp` compares the memory at `[rcx+rax]`, which holds 82 (in hex `0x52`), with the number `0`. Secretly it subtracts: 82 − 0 = 82. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3011` (`Title+17`): `52`. The lowest byte stands first. Reading does not change them.

#### Step 78 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x11               17                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 17 (in hex `0x11`). `inc` adds 1, and now it holds 18 (in hex `0x12`).
- **Registers:**  `rax` was `0x11` and is now `0x12`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3012
0x7ff7264f3012 <__data_start__+18>:    0x4f
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3012
0x7ff7264f3012 <__data_start__+18>:    0x4f
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds 18 (in hex `0x12`). It calculates `rcx+rax` and gets `0x7ff7264f3012`. That is the place that we call `Title+18`. `cmp` compares the memory at `[rcx+rax]`, which holds 79 (in hex `0x4f`), with the number `0`. Secretly it subtracts: 79 − 0 = 79. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3012` (`Title+18`): `4f`. The lowest byte stands first. Reading does not change them.

#### Step 82 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1458     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f1458`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 170, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1458 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145a     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 18 (in hex `0x12`). `inc` adds 1, and now it holds 19 (in hex `0x13`).
- **Registers:**  `rax` was `0x12` and is now `0x13`. `rip` was `0x7ff7264f1458` and is now `0x7ff7264f145a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 170, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x7ff7264f145a <Length.Length_Next+8>:    jmp    0x7ff7264f1452 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1452     <Length.Length_Next>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7264f145a` and is now `0x7ff7264f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 170, line 47: `cmp byte [rcx+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7264f1452 <Length.Length_Next>:    cmp    BYTE PTR [rcx+rax*1],0x0
(gdb) x/1xb 0x7ff7264f3013
0x7ff7264f3013 <__data_start__+19>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1456     <Length.Length_Next…
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7264f3013
0x7ff7264f3013 <__data_start__+19>:    0x00
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7264f3000` and `rax` holds 19 (in hex `0x13`). It calculates `rcx+rax` and gets `0x7ff7264f3013`. That is the place that we call `Title+19`. `cmp` compares the memory at `[rcx+rax]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7264f1452` and is now `0x7ff7264f1456`. The instruction is 4 bytes long (`80 3c 01 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7264f3013` (`Title+19`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 86 of 170, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7264f1456 <Length.Length_Next+4>:    je     0x7ff7264f145c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f145c     <Length.Length_Done>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7264f1481    0x00007ffd15fe9e20
0x5ffe68:    0x00007ff7264f3000    0x00000000008071e0
0x5ffe78:    0x00000000008036f8    0x00007ff7264f7040
0x5ffe88:    0x00007ff7264f10c9    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Length_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7264f1456` and is now `0x7ff7264f145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 170, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7264f145c <Length.Length_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1481     <main.main_Count+12>
  rbx 0x7ff7264f7040     140699476389952        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7264f1481`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7264f145c` and is now `0x7ff7264f1481`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `81 14 4f 26 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 88 of 170, line 73: `mov ebx, eax`

*keep the count*

```text
(gdb) x/i $rip
=> 0x7ff7264f1481 <main.main_Count+12>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1483     <main.main_Line>
* rbx 0x13               19                     r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7264f3000     140699476373504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is 19 (in hex `0x13`). Before, `ebx` held `0x264f7040`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff7264f7040` and is now `0x13`. `rip` was `0x7ff7264f1481` and is now `0x7ff7264f1483`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 170, line 75: `mov ecx, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1483 <main.main_Line>:    mov    ecx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1488     <main.main_Line+5>
  rbx 0x13               19                     r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x3d               61                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x264f3000`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff7264f3000` and is now `0x3d`. `rip` was `0x7ff7264f1483` and is now `0x7ff7264f1488`. The instruction is 5 bytes long (`b9 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 170, line 76: `call putchar`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x7ff7264f1488 <main.main_Line+5>:    call   0x7ff7264f2790 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148d     <main.main_Line+10>
  rbx 0x13               19                   * r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x13` and is now `0x3d`. `rcx` was `0x3d` and is now `0x5ffe10`. `r9` was `0x2042` and is now `0x1`. `r10` was `0x1` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff7264f1488` and is now `0x7ff7264f148d`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 170, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x7ff7264f148d <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148f     <main.main_Line+12>
* rbx 0x12               18                     r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 19 (in hex `0x13`). `dec` subtracts 1, and now it holds 18 (in hex `0x12`).
- **Registers:**  `rbx` was `0x13` and is now `0x12`. `rip` was `0x7ff7264f148d` and is now `0x7ff7264f148f`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 170, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x7ff7264f148f <main.main_Line+12>:    jne    0x7ff7264f1483 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1483     <main.main_Line>
  rbx 0x12               18                     r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7264f148f` and is now `0x7ff7264f1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 170, line 75: `mov ecx, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1483 <main.main_Line>:    mov    ecx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1488     <main.main_Line+5>
  rbx 0x12               18                     r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x3d               61                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffe10`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffe10` and is now `0x3d`. `rip` was `0x7ff7264f1483` and is now `0x7ff7264f1488`. The instruction is 5 bytes long (`b9 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 170, line 76: `call putchar`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x7ff7264f1488 <main.main_Line+5>:    call   0x7ff7264f2790 <putchar>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148d     <main.main_Line+10>
  rbx 0x12               18                     r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x3d` and is now `0x5ffe10`. `rip` was `0x7ff7264f1488` and is now `0x7ff7264f148d`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 95 of 170, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x7ff7264f148d <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148f     <main.main_Line+12>
* rbx 0x11               17                     r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 18 (in hex `0x12`). `dec` subtracts 1, and now it holds 17 (in hex `0x11`).
- **Registers:**  `rbx` was `0x12` and is now `0x11`. `rip` was `0x7ff7264f148d` and is now `0x7ff7264f148f`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 170, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x7ff7264f148f <main.main_Line+12>:    jne    0x7ff7264f1483 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1483     <main.main_Line>
  rbx 0x11               17                     r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7264f148f` and is now `0x7ff7264f1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 170, line 75: `mov ecx, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1483 <main.main_Line>:    mov    ecx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1488     <main.main_Line+5>
  rbx 0x11               17                     r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x3d               61                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffe10`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffe10` and is now `0x3d`. `rip` was `0x7ff7264f1483` and is now `0x7ff7264f1488`. The instruction is 5 bytes long (`b9 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 170, line 76: `call putchar`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x7ff7264f1488 <main.main_Line+5>:    call   0x7ff7264f2790 <putchar>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148d     <main.main_Line+10>
  rbx 0x11               17                     r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x3d` and is now `0x5ffe10`. `rip` was `0x7ff7264f1488` and is now `0x7ff7264f148d`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 99 of 170, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x7ff7264f148d <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148f     <main.main_Line+12>
* rbx 0x10               16                     r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 17 (in hex `0x11`). `dec` subtracts 1, and now it holds 16 (in hex `0x10`).
- **Registers:**  `rbx` was `0x11` and is now `0x10`. `rip` was `0x7ff7264f148d` and is now `0x7ff7264f148f`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 170, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x7ff7264f148f <main.main_Line+12>:    jne    0x7ff7264f1483 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1483     <main.main_Line>
  rbx 0x10               16                     r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7264f148f` and is now `0x7ff7264f1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 170, line 75: `mov ecx, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1483 <main.main_Line>:    mov    ecx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1488     <main.main_Line+5>
  rbx 0x10               16                     r9  0x1                1                      eflags 0x202              [ IF ]
* rcx 0x3d               61                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffe10`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffe10` and is now `0x3d`. `rip` was `0x7ff7264f1483` and is now `0x7ff7264f1488`. The instruction is 5 bytes long (`b9 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 170, line 76: `call putchar`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x7ff7264f1488 <main.main_Line+5>:    call   0x7ff7264f2790 <putchar>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148d     <main.main_Line+10>
  rbx 0x10               16                     r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x3d` and is now `0x5ffe10`. `rip` was `0x7ff7264f1488` and is now `0x7ff7264f148d`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 103 of 170, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x7ff7264f148d <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148f     <main.main_Line+12>
* rbx 0xf                15                     r9  0x1                1                    * eflags 0x216              [ PF AF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 16 (in hex `0x10`). `dec` subtracts 1, and now it holds 15 (in hex `0xf`).
- **Registers:**  `rbx` was `0x10` and is now `0xf`. `rip` was `0x7ff7264f148d` and is now `0x7ff7264f148f`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 170, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x7ff7264f148f <main.main_Line+12>:    jne    0x7ff7264f1483 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1483     <main.main_Line>
  rbx 0xf                15                     r9  0x1                1                      eflags 0x216              [ PF AF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7264f148f` and is now `0x7ff7264f1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 170, line 75: `mov ecx, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1483 <main.main_Line>:    mov    ecx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1488     <main.main_Line+5>
  rbx 0xf                15                     r9  0x1                1                      eflags 0x216              [ PF AF IF ]
* rcx 0x3d               61                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffe10`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffe10` and is now `0x3d`. `rip` was `0x7ff7264f1483` and is now `0x7ff7264f1488`. The instruction is 5 bytes long (`b9 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 170, line 76: `call putchar`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x7ff7264f1488 <main.main_Line+5>:    call   0x7ff7264f2790 <putchar>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148d     <main.main_Line+10>
  rbx 0xf                15                     r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x3d` and is now `0x5ffe10`. `rip` was `0x7ff7264f1488` and is now `0x7ff7264f148d`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 170, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x7ff7264f148d <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148f     <main.main_Line+12>
* rbx 0xe                14                     r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 15 (in hex `0xf`). `dec` subtracts 1, and now it holds 14 (in hex `0xe`).
- **Registers:**  `rbx` was `0xf` and is now `0xe`. `rip` was `0x7ff7264f148d` and is now `0x7ff7264f148f`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 170, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x7ff7264f148f <main.main_Line+12>:    jne    0x7ff7264f1483 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1483     <main.main_Line>
  rbx 0xe                14                     r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7264f148f` and is now `0x7ff7264f1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 170, line 75: `mov ecx, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1483 <main.main_Line>:    mov    ecx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1488     <main.main_Line+5>
  rbx 0xe                14                     r9  0x1                1                      eflags 0x202              [ IF ]
* rcx 0x3d               61                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffe10`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffe10` and is now `0x3d`. `rip` was `0x7ff7264f1483` and is now `0x7ff7264f1488`. The instruction is 5 bytes long (`b9 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 170, line 76: `call putchar`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x7ff7264f1488 <main.main_Line+5>:    call   0x7ff7264f2790 <putchar>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148d     <main.main_Line+10>
  rbx 0xe                14                     r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x3d` and is now `0x5ffe10`. `rip` was `0x7ff7264f1488` and is now `0x7ff7264f148d`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 111 of 170, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x7ff7264f148d <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148f     <main.main_Line+12>
* rbx 0xd                13                     r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 14 (in hex `0xe`). `dec` subtracts 1, and now it holds 13 (in hex `0xd`).
- **Registers:**  `rbx` was `0xe` and is now `0xd`. `rip` was `0x7ff7264f148d` and is now `0x7ff7264f148f`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 170, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x7ff7264f148f <main.main_Line+12>:    jne    0x7ff7264f1483 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1483     <main.main_Line>
  rbx 0xd                13                     r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7264f148f` and is now `0x7ff7264f1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 170, line 75: `mov ecx, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1483 <main.main_Line>:    mov    ecx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1488     <main.main_Line+5>
  rbx 0xd                13                     r9  0x1                1                      eflags 0x202              [ IF ]
* rcx 0x3d               61                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffe10`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffe10` and is now `0x3d`. `rip` was `0x7ff7264f1483` and is now `0x7ff7264f1488`. The instruction is 5 bytes long (`b9 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 170, line 76: `call putchar`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x7ff7264f1488 <main.main_Line+5>:    call   0x7ff7264f2790 <putchar>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148d     <main.main_Line+10>
  rbx 0xd                13                     r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x3d` and is now `0x5ffe10`. `rip` was `0x7ff7264f1488` and is now `0x7ff7264f148d`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 115 of 170, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x7ff7264f148d <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148f     <main.main_Line+12>
* rbx 0xc                12                     r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 13 (in hex `0xd`). `dec` subtracts 1, and now it holds 12 (in hex `0xc`).
- **Registers:**  `rbx` was `0xd` and is now `0xc`. `rip` was `0x7ff7264f148d` and is now `0x7ff7264f148f`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 170, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x7ff7264f148f <main.main_Line+12>:    jne    0x7ff7264f1483 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1483     <main.main_Line>
  rbx 0xc                12                     r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7264f148f` and is now `0x7ff7264f1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 170, line 75: `mov ecx, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1483 <main.main_Line>:    mov    ecx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1488     <main.main_Line+5>
  rbx 0xc                12                     r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x3d               61                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffe10`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffe10` and is now `0x3d`. `rip` was `0x7ff7264f1483` and is now `0x7ff7264f1488`. The instruction is 5 bytes long (`b9 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 170, line 76: `call putchar`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x7ff7264f1488 <main.main_Line+5>:    call   0x7ff7264f2790 <putchar>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148d     <main.main_Line+10>
  rbx 0xc                12                     r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x3d` and is now `0x5ffe10`. `rip` was `0x7ff7264f1488` and is now `0x7ff7264f148d`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 119 of 170, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x7ff7264f148d <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148f     <main.main_Line+12>
* rbx 0xb                11                     r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 12 (in hex `0xc`). `dec` subtracts 1, and now it holds 11 (in hex `0xb`).
- **Registers:**  `rbx` was `0xc` and is now `0xb`. `rip` was `0x7ff7264f148d` and is now `0x7ff7264f148f`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 170, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x7ff7264f148f <main.main_Line+12>:    jne    0x7ff7264f1483 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1483     <main.main_Line>
  rbx 0xb                11                     r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7264f148f` and is now `0x7ff7264f1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 170, line 75: `mov ecx, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1483 <main.main_Line>:    mov    ecx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1488     <main.main_Line+5>
  rbx 0xb                11                     r9  0x1                1                      eflags 0x202              [ IF ]
* rcx 0x3d               61                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffe10`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffe10` and is now `0x3d`. `rip` was `0x7ff7264f1483` and is now `0x7ff7264f1488`. The instruction is 5 bytes long (`b9 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 170, line 76: `call putchar`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x7ff7264f1488 <main.main_Line+5>:    call   0x7ff7264f2790 <putchar>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148d     <main.main_Line+10>
  rbx 0xb                11                     r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x3d` and is now `0x5ffe10`. `rip` was `0x7ff7264f1488` and is now `0x7ff7264f148d`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 123 of 170, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x7ff7264f148d <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148f     <main.main_Line+12>
* rbx 0xa                10                     r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 11 (in hex `0xb`). `dec` subtracts 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `rbx` was `0xb` and is now `0xa`. `rip` was `0x7ff7264f148d` and is now `0x7ff7264f148f`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 170, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x7ff7264f148f <main.main_Line+12>:    jne    0x7ff7264f1483 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1483     <main.main_Line>
  rbx 0xa                10                     r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7264f148f` and is now `0x7ff7264f1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 170, line 75: `mov ecx, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1483 <main.main_Line>:    mov    ecx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1488     <main.main_Line+5>
  rbx 0xa                10                     r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x3d               61                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffe10`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffe10` and is now `0x3d`. `rip` was `0x7ff7264f1483` and is now `0x7ff7264f1488`. The instruction is 5 bytes long (`b9 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 170, line 76: `call putchar`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x7ff7264f1488 <main.main_Line+5>:    call   0x7ff7264f2790 <putchar>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148d     <main.main_Line+10>
  rbx 0xa                10                     r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x3d` and is now `0x5ffe10`. `rip` was `0x7ff7264f1488` and is now `0x7ff7264f148d`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 127 of 170, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x7ff7264f148d <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148f     <main.main_Line+12>
* rbx 0x9                9                      r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 10 (in hex `0xa`). `dec` subtracts 1, and now it holds `9`.
- **Registers:**  `rbx` was `0xa` and is now `0x9`. `rip` was `0x7ff7264f148d` and is now `0x7ff7264f148f`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 170, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x7ff7264f148f <main.main_Line+12>:    jne    0x7ff7264f1483 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1483     <main.main_Line>
  rbx 0x9                9                      r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7264f148f` and is now `0x7ff7264f1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 170, line 75: `mov ecx, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1483 <main.main_Line>:    mov    ecx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1488     <main.main_Line+5>
  rbx 0x9                9                      r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x3d               61                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffe10`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffe10` and is now `0x3d`. `rip` was `0x7ff7264f1483` and is now `0x7ff7264f1488`. The instruction is 5 bytes long (`b9 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 170, line 76: `call putchar`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x7ff7264f1488 <main.main_Line+5>:    call   0x7ff7264f2790 <putchar>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148d     <main.main_Line+10>
  rbx 0x9                9                      r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x3d` and is now `0x5ffe10`. `rip` was `0x7ff7264f1488` and is now `0x7ff7264f148d`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 131 of 170, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x7ff7264f148d <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f148f     <main.main_Line+12>
* rbx 0x8                8                      r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held `9`. `dec` subtracts 1, and now it holds `8`.
- **Registers:**  `rbx` was `0x9` and is now `0x8`. `rip` was `0x7ff7264f148d` and is now `0x7ff7264f148f`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 170, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x7ff7264f148f <main.main_Line+12>:    jne    0x7ff7264f1483 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1483     <main.main_Line>
  rbx 0x8                8                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7264f148f` and is now `0x7ff7264f1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 170, line 75: `mov ecx, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7264f1483 <main.main_Line>:    mov    ecx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7264f1488     <main.main_Line+5>
  rbx 0x8                8                      r9  0x1                1                      eflags 0x202              [ IF ]
* rcx 0x3d               61                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7264f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7264f3000
0x5ffe70:    0x00000000008071e0    0x00000000008036f8
0x5ffe80:    0x00007ff7264f7040    0x00007ff7264f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7264f3000
0x7ff7264f3000 <__data_start__>:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x7ff7264f3008 <__data_start__+8>:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x7ff7264f3010 <__data_start__+16>:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffe10`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffe10` and is now `0x3d`. `rip` was `0x7ff7264f1483` and is now `0x7ff7264f1488`. The instruction is 5 bytes long (`b9 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 133 of the 170 steps of `length`.** You find all of them in the extra book [28-output.pdf](../textbook/steps/28-output.pdf).

---

## More Programs

The extra book [28-output.pdf](../textbook/steps/28-output.pdf) shows the steps of the other programs of this chapter, too: `broken` (4), `checker` (601), `fixed` (7), `healthbar` (291), `order` (8), `scores` (16).

[Back to Week 40](WEEK040.md)
