# Week 35a: Every Line and Every Step in GDB

This is the second notebook of [Week 35](WEEK035.md), *Functions: call, ret and the Return Address*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `square.asm`: the source code

```nasm
;
; FILE: square.asm
;
; DESCRIPTION:
; A function that is used three times.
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
  db        "%d", 10, 0                                         ; line for one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies a number by itself.
;
; @details It touches no other register.
;
; @param   ecx  the number
; @retval  eax  the product
;
Square:
.Square_Calculate:
  mov       eax, ecx                                            ; copy the number
  imul      eax, eax                                            ; multiply it by itself
  ret                                                           ; return to caller

;
; @brief   Shows three squares.
;
; @details The same two instructions do all three.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_First:
  mov       ecx, 5                                              ; load the number
  call      Square                                              ; calculate the square
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the result
  call      printf                                              ; show it
.main_Second:
  mov       ecx, 12                                             ; load the number
  call      Square                                              ; calculate the square
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the result
  call      printf                                              ; show it
.main_Third:
  mov       ecx, 100                                            ; load the number
  call      Square                                              ; calculate the square
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the result
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 12       | `default rel`           | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`         | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`           | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`         | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                 | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "%d", 10, 0`        | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`         | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `Square:`               | The function `Square` begins here. What it does: Multiplies a number by itself. |
| 41       | `.Square_Calculate:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Square_Calculate`. |
| 42       | `mov eax, ecx`          | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 43       | `imul eax, eax`         | It multiplies `eax` by the number in `eax`. The product stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 44       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 54       | `main:`                 | The function `main` begins here. What it does: Shows three squares. |
| 55       | `.main_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 56       | `sub rsp, 40`           | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 57       | `.main_First:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_First`. |
| 58       | `mov ecx, 5`            | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 59       | `call Square`           | It calls the function `Square`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Square`. When `Square` is done, its `ret` comes back to the next line. What `Square` does: Multiplies a number by itself. |
| 60       | `lea rcx, [Text]`       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `mov edx, eax`          | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 62       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 63       | `.main_Second:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Second`. |
| 64       | `mov ecx, 12`           | It puts the number 12 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 65       | `call Square`           | It calls the function `Square`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Square`. When `Square` is done, its `ret` comes back to the next line. What `Square` does: Multiplies a number by itself. |
| 66       | `lea rcx, [Text]`       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `mov edx, eax`          | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 68       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 69       | `.main_Third:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Third`. |
| 70       | `mov ecx, 100`          | It puts the number 100 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 71       | `call Square`           | It calls the function `Square`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Square`. When `Square` is done, its `ret` comes back to the next line. What `Square` does: Multiplies a number by itself. |
| 72       | `lea rcx, [Text]`       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `mov edx, eax`          | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 74       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 75       | `.main_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 76       | `xor eax, eax`          | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 77       | `add rsp, 40`           | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 78       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `square` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK035
PS> nasm -f win64 square.asm
PS> gcc square.obj -o square.exe
PS> gdb -q .\square.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7727b1456 in main ()
(gdb) x/i $rip
=> 0x7ff7727b1456 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 35 square
```

#### Step 1 of 28, line 56: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7727b1456 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7727b7170     140700754342256        r8  0x6e71e0           7238112              * rip    0x7ff7727b145a     <main.main_First>
  rbx 0x7ff7727b7040     140700754341952        r9  0x6e36f8           7223032                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x474f7f0f87af     78406759712687         cs     0x33               51
  rdx 0x6ddef0           7200496                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7727b7040
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff7727b1456` and is now `0x7ff7727b145a`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 28, line 58: `mov ecx, 5`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7727b145a <main.main_First>:    mov    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ff7727b7170     140700754342256        r8  0x6e71e0           7238112              * rip    0x7ff7727b145f     <main.main_First+5>
  rbx 0x7ff7727b7040     140700754341952        r9  0x6e36f8           7223032                eflags 0x206              [ PF IF ]
* rcx 0x5                5                      r10 0x474f7f0f87af     78406759712687         cs     0x33               51
  rdx 0x6ddef0           7200496                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7727b7040
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `5` into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x5`. `rip` was `0x7ff7727b145a` and is now `0x7ff7727b145f`. The instruction is 5 bytes long (`b9 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 28, line 59: `call Square`

*calculate the square*

```text
(gdb) x/i $rip
=> 0x7ff7727b145f <main.main_First+5>:    call   0x7ff7727b1450 <Square.Square_Calculate>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7727b7170     140700754342256        r8  0x6e71e0           7238112              * rip    0x7ff7727b1450     <Square.Square_Calc…
  rbx 0x7ff7727b7040     140700754341952        r9  0x6e36f8           7223032                eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x474f7f0f87af     78406759712687         cs     0x33               51
  rdx 0x6ddef0           7200496                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7727b1464    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7727b7040    0x0000000000000001
0x5ffe88:    0x00007ff7727b10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7727b1464`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Square`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7727b145f` and is now `0x7ff7727b1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `64 14 7b 72 f7 7f 00 00`. As a number that is `0x7ff7727b1464`.

#### Step 4 of 28, line 42: `mov eax, ecx`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff7727b1450 <Square.Square_Calculate>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r8  0x6e71e0           7238112              * rip    0x7ff7727b1452     <Square.Square_Calc…
  rbx 0x7ff7727b7040     140700754341952        r9  0x6e36f8           7223032                eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x474f7f0f87af     78406759712687         cs     0x33               51
  rdx 0x6ddef0           7200496                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7727b1464    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7727b7040    0x0000000000000001
0x5ffe88:    0x00007ff7727b10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is `5`. Before, `eax` held `0x727b7170`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7727b7170` and is now `0x5`. `rip` was `0x7ff7727b1450` and is now `0x7ff7727b1452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 28, line 43: `imul eax, eax`

*multiply it by itself*

```text
(gdb) x/i $rip
=> 0x7ff7727b1452 <Square.Square_Calculate+2>:    imul   eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x19               25                     r8  0x6e71e0           7238112              * rip    0x7ff7727b1455     <Square.Square_Calc…
  rbx 0x7ff7727b7040     140700754341952        r9  0x6e36f8           7223032              * eflags 0x202              [ IF ]
  rcx 0x5                5                      r10 0x474f7f0f87af     78406759712687         cs     0x33               51
  rdx 0x6ddef0           7200496                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7727b1464    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7727b7040    0x0000000000000001
0x5ffe88:    0x00007ff7727b10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 5 × 5 = 25. The result goes into `eax`.
- **Registers:**  `rax` was `0x5` and is now `0x19`. `rip` was `0x7ff7727b1452` and is now `0x7ff7727b1455`. The instruction is 3 bytes long (`0f af c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 28, line 44: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7727b1455 <Square.Square_Calculate+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x6e71e0           7238112              * rip    0x7ff7727b1464     <main.main_First+10>
  rbx 0x7ff7727b7040     140700754341952        r9  0x6e36f8           7223032                eflags 0x202              [ IF ]
  rcx 0x5                5                      r10 0x474f7f0f87af     78406759712687         cs     0x33               51
  rdx 0x6ddef0           7200496                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7727b7040
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7727b1464`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7727b1455` and is now `0x7ff7727b1464`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `64 14 7b 72 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 7 of 28, line 60: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7727b1464 <main.main_First+10>:    lea    rcx,[rip+0x1b95]        # 0x7ff7727b3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x6e71e0           7238112              * rip    0x7ff7727b146b     <main.main_First+17>
  rbx 0x7ff7727b7040     140700754341952        r9  0x6e36f8           7223032                eflags 0x202              [ IF ]
* rcx 0x7ff7727b3000     140700754325504        r10 0x474f7f0f87af     78406759712687         cs     0x33               51
  rdx 0x6ddef0           7200496                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7727b7040
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7727b3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5` and is now `0x7ff7727b3000`. `rip` was `0x7ff7727b1464` and is now `0x7ff7727b146b`. The instruction is 7 bytes long (`48 8d 0d 95 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 28, line 61: `mov edx, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x7ff7727b146b <main.main_First+17>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x6e71e0           7238112              * rip    0x7ff7727b146d     <main.main_First+19>
  rbx 0x7ff7727b7040     140700754341952        r9  0x6e36f8           7223032                eflags 0x202              [ IF ]
  rcx 0x7ff7727b3000     140700754325504        r10 0x474f7f0f87af     78406759712687         cs     0x33               51
* rdx 0x19               25                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7727b7040
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 25 (in hex `0x19`). Before, `edx` held `0x6ddef0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6ddef0` and is now `0x19`. `rip` was `0x7ff7727b146b` and is now `0x7ff7727b146d`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 28, line 62: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7727b146d <main.main_First+19>:    call   0x7ff7727b2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b1472     <main.main_Second>
  rbx 0x7ff7727b7040     140700754341952      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000019
0x5ffe70:    0x00000000006e71e0    0x00000000006e36f8
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x19` and is now `0x3`. `rcx` was `0x7ff7727b3000` and is now `0x5ffdb0`. `rdx` was `0x19` and is now `0x10000`. `r8` was `0x6e71e0` and is now `0x7ffffffffffffffc`. `r9` was `0x6e36f8` and is now `0x2042`. `r10` was `0x474f7f0f87af` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7727b146d` and is now `0x7ff7727b1472`. The instruction is 5 bytes long (`e8 8e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 28, line 64: `mov ecx, 12`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7727b1472 <main.main_Second>:    mov    ecx,0xc
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b1477     <main.main_Second+5>
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0xc                12                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000019
0x5ffe70:    0x00000000006e71e0    0x00000000006e36f8
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 12 (in hex `0xc`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0xc`. `rip` was `0x7ff7727b1472` and is now `0x7ff7727b1477`. The instruction is 5 bytes long (`b9 0c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 28, line 65: `call Square`

*calculate the square*

```text
(gdb) x/i $rip
=> 0x7ff7727b1477 <main.main_Second+5>:    call   0x7ff7727b1450 <Square.Square_Calculate>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b1450     <Square.Square_Calc…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0xc                12                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7727b147c    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000019    0x00000000006e71e0
0x5ffe78:    0x00000000006e36f8    0x0000000000000001
0x5ffe88:    0x00007ff7727b10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7727b147c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Square`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7727b1477` and is now `0x7ff7727b1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `7c 14 7b 72 f7 7f 00 00`. As a number that is `0x7ff7727b147c`.

#### Step 12 of 28, line 42: `mov eax, ecx`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff7727b1450 <Square.Square_Calculate>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0xc                12                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b1452     <Square.Square_Calc…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0xc                12                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7727b147c    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000019    0x00000000006e71e0
0x5ffe78:    0x00000000006e36f8    0x0000000000000001
0x5ffe88:    0x00007ff7727b10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 12 (in hex `0xc`). Before, `eax` held `3`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x3` and is now `0xc`. `rip` was `0x7ff7727b1450` and is now `0x7ff7727b1452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 28, line 43: `imul eax, eax`

*multiply it by itself*

```text
(gdb) x/i $rip
=> 0x7ff7727b1452 <Square.Square_Calculate+2>:    imul   eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x90               144                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b1455     <Square.Square_Calc…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0xc                12                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7727b147c    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000019    0x00000000006e71e0
0x5ffe78:    0x00000000006e36f8    0x0000000000000001
0x5ffe88:    0x00007ff7727b10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 12 × 12 = 144. The result goes into `eax`.
- **Registers:**  `rax` was `0xc` and is now `0x90`. `rip` was `0x7ff7727b1452` and is now `0x7ff7727b1455`. The instruction is 3 bytes long (`0f af c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 28, line 44: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7727b1455 <Square.Square_Calculate+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x90               144                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b147c     <main.main_Second+1…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0xc                12                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000019
0x5ffe70:    0x00000000006e71e0    0x00000000006e36f8
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7727b147c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7727b1455` and is now `0x7ff7727b147c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `7c 14 7b 72 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 15 of 28, line 66: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7727b147c <main.main_Second+10>:    lea    rcx,[rip+0x1b7d]        # 0x7ff7727b3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x90               144                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b1483     <main.main_Second+1…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff7727b3000     140700754325504        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000019
0x5ffe70:    0x00000000006e71e0    0x00000000006e36f8
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7727b3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0xc` and is now `0x7ff7727b3000`. `rip` was `0x7ff7727b147c` and is now `0x7ff7727b1483`. The instruction is 7 bytes long (`48 8d 0d 7d 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 28, line 67: `mov edx, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x7ff7727b1483 <main.main_Second+17>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x90               144                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b1485     <main.main_Second+1…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7727b3000     140700754325504        r10 0x1                1                      cs     0x33               51
* rdx 0x90               144                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000019
0x5ffe70:    0x00000000006e71e0    0x00000000006e36f8
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 144 (in hex `0x90`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x90`. `rip` was `0x7ff7727b1483` and is now `0x7ff7727b1485`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 28, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7727b1485 <main.main_Second+19>:    call   0x7ff7727b2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b148a     <main.main_Third>
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000090
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x90` and is now `0x4`. `rcx` was `0x7ff7727b3000` and is now `0x5ffdb0`. `rdx` was `0x90` and is now `0x10000`. `r10` was `0x1` and is now `0x5ffa7d`. `rip` was `0x7ff7727b1485` and is now `0x7ff7727b148a`. The instruction is 5 bytes long (`e8 76 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 28, line 70: `mov ecx, 100`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7727b148a <main.main_Third>:    mov    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b148f     <main.main_Third+5>
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x64               100                    r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000090
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 100 (in hex `0x64`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x64`. `rip` was `0x7ff7727b148a` and is now `0x7ff7727b148f`. The instruction is 5 bytes long (`b9 64 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 28, line 71: `call Square`

*calculate the square*

```text
(gdb) x/i $rip
=> 0x7ff7727b148f <main.main_Third+5>:    call   0x7ff7727b1450 <Square.Square_Calculate>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b1450     <Square.Square_Calc…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7727b1494    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000090    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x0000000000000001
0x5ffe88:    0x00007ff7727b10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7727b1494`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Square`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7727b148f` and is now `0x7ff7727b1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `94 14 7b 72 f7 7f 00 00`. As a number that is `0x7ff7727b1494`.

#### Step 20 of 28, line 42: `mov eax, ecx`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff7727b1450 <Square.Square_Calculate>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b1452     <Square.Square_Calc…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7727b1494    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000090    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x0000000000000001
0x5ffe88:    0x00007ff7727b10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 100 (in hex `0x64`). Before, `eax` held `4`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x4` and is now `0x64`. `rip` was `0x7ff7727b1450` and is now `0x7ff7727b1452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 28, line 43: `imul eax, eax`

*multiply it by itself*

```text
(gdb) x/i $rip
=> 0x7ff7727b1452 <Square.Square_Calculate+2>:    imul   eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x2710             10000                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b1455     <Square.Square_Calc…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7727b1494    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000090    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x0000000000000001
0x5ffe88:    0x00007ff7727b10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 100 × 100 = 10000. The result goes into `eax`.
- **Registers:**  `rax` was `0x64` and is now `0x2710`. `rip` was `0x7ff7727b1452` and is now `0x7ff7727b1455`. The instruction is 3 bytes long (`0f af c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 28, line 44: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7727b1455 <Square.Square_Calculate+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2710             10000                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b1494     <main.main_Third+10>
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000090
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7727b1494`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7727b1455` and is now `0x7ff7727b1494`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `94 14 7b 72 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 28, line 72: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7727b1494 <main.main_Third+10>:    lea    rcx,[rip+0x1b65]        # 0x7ff7727b3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x2710             10000                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b149b     <main.main_Third+17>
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7727b3000     140700754325504        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000090
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7727b3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x64` and is now `0x7ff7727b3000`. `rip` was `0x7ff7727b1494` and is now `0x7ff7727b149b`. The instruction is 7 bytes long (`48 8d 0d 65 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 28, line 73: `mov edx, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x7ff7727b149b <main.main_Third+17>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x2710             10000                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b149d     <main.main_Third+19>
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7727b3000     140700754325504        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x2710             10000                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000090
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 10000 (in hex `0x2710`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2710`. `rip` was `0x7ff7727b149b` and is now `0x7ff7727b149d`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 28, line 74: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7727b149d <main.main_Third+19>:    call   0x7ff7727b2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b14a2     <main.main_Pop_Regi…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7b           6290043                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002710
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2710` and is now `0x6`. `rcx` was `0x7ff7727b3000` and is now `0x5ffdb0`. `rdx` was `0x2710` and is now `0x10000`. `r10` was `0x5ffa7d` and is now `0x5ffa7b`. `rip` was `0x7ff7727b149d` and is now `0x7ff7727b14a2`. The instruction is 5 bytes long (`e8 5e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 28, line 76: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7727b14a2 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b14a4     <main.main_Pop_Regi…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002710
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7727b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `6`.
- **Registers:**  `rax` was `0x6` and is now `0x0`. `rip` was `0x7ff7727b14a2` and is now `0x7ff7727b14a4`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 28, line 77: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7727b14a4 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b14a8     <main.main_Pop_Regi…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7727b10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7727b14b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff7727b14a4` and is now `0x7ff7727b14a8`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 28, line 78: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7727b14a8 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7727b10c9     <__tmainCRTStartup+…
  rbx 0x7ff7727b7040     140700754341952        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6ddef0           7200496                es     0x2b               43
  rbp 0x7ff7727b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6dde70           7200368                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7727b14b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff7727b3000
0x7ff7727b3000 <__data_start__>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7727b10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7727b14a8` and is now `0x7ff7727b10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 7b 72 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `wayback.asm`: the source code

```nasm
;
; FILE: wayback.asm
;
; DESCRIPTION:
; Looks at its own return address.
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
  db        "The same: %d", 10, 0                               ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives the address to which it will return.
;
; @details At the first line of a function it lies on top of the stack.
;
; @param   None
; @retval  rax  the return address
;
Top:
.Top_Read:
  mov       rax, [rsp]                                          ; read the top of the stack
  ret                                                           ; return to caller

;
; @brief   Compares the return address with the next line.
;
; @details lea gives the address of a line, just as it does for data.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Top                                                 ; ask for the return address
.main_Next_Line:
  lea       rcx, [.main_Next_Line]                              ; load address of this line
  xor       edx, edx                                            ; clear the answer
  cmp       rax, rcx                                            ; compare both addresses
  sete      dl                                                  ; 1 if they are the same
.main_Show:
  mov       edx, edx                                            ; load the answer
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                     | **What it does**                                             |
| -------- | ---------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`              | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`              | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                      | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "The same: %d", 10, 0`   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`              | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `Top:`                       | The function `Top` begins here. What it does: Gives the address to which it will return. |
| 41       | `.Top_Read:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Top_Read`. |
| 42       | `mov rax, [rsp]`             | It goes to the memory at the address in `rsp`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 43       | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 53       | `main:`                      | The function `main` begins here. What it does: Compares the return address with the next line. |
| 54       | `.main_Push_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 55       | `sub rsp, 40`                | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 56       | `call Top`                   | It calls the function `Top`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Top`. When `Top` is done, its `ret` comes back to the next line. What `Top` does: Gives the address to which it will return. |
| 57       | `.main_Next_Line:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next_Line`. |
| 58       | `lea rcx, [.main_Next_Line]` | It works out the address in `.main_Next_Line` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 59       | `xor edx, edx`               | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 60       | `cmp rax, rcx`               | It compares the number in `rax` (8 bytes) with the number in `rcx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 61       | `sete dl`                    | It writes 1 into `dl` if both numbers were equal (ZF is 1), and 0 if not. No flag changes. |
| 62       | `.main_Show:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 63       | `mov edx, edx`               | It copies the number in `edx` into `edx`. `edx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 64       | `lea rcx, [Text]`            | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `call printf`                | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 66       | `.main_Pop_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 67       | `xor eax, eax`               | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 68       | `add rsp, 40`                | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 69       | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `wayback` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK035
PS> nasm -f win64 wayback.asm
PS> gcc wayback.obj -o wayback.exe
PS> gdb -q .\wayback.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6632d1455 in main ()
(gdb) x/i $rip
=> 0x7ff6632d1455 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 35 wayback
```

#### Step 1 of 14, line 55: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6632d1455 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6632d7170     140696202604912        r8  0x7d71e0           8221152              * rip    0x7ff6632d1459     <main+4>
  rbx 0x7ff6632d7040     140696202604608        r9  0x7d36f8           8206072                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd6c9ab2e4544     236161648706884        cs     0x33               51
  rdx 0x7cdef0           8183536                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6632d7040
0x5ffe80:    0x0000000000000001    0x00007ff6632d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff6632d1455` and is now `0x7ff6632d1459`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 14, line 56: `call Top`

*ask for the return address*

```text
(gdb) x/i $rip
=> 0x7ff6632d1459 <main+4>:    call   0x7ff6632d1450 <Top.Top_Read>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6632d7170     140696202604912        r8  0x7d71e0           8221152              * rip    0x7ff6632d1450     <Top.Top_Read>
  rbx 0x7ff6632d7040     140696202604608        r9  0x7d36f8           8206072                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd6c9ab2e4544     236161648706884        cs     0x33               51
  rdx 0x7cdef0           8183536                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6632d145e    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6632d7040    0x0000000000000001
0x5ffe88:    0x00007ff6632d10c9    0x00007ff600000002
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6632d145e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Top`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6632d1459` and is now `0x7ff6632d1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `5e 14 2d 63 f6 7f 00 00`. As a number that is `0x7ff6632d145e`.

#### Step 3 of 14, line 42: `mov rax, [rsp]`

*read the top of the stack*

```text
(gdb) x/i $rip
=> 0x7ff6632d1450 <Top.Top_Read>:    mov    rax,QWORD PTR [rsp]
(gdb) x/8xb 0x5ffe58
0x5ffe58:    0x5e    0x14    0x2d    0x63    0xf6    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7ff6632d145e     140696202581086        r8  0x7d71e0           8221152              * rip    0x7ff6632d1454     <Top.Top_Read+4>
  rbx 0x7ff6632d7040     140696202604608        r9  0x7d36f8           8206072                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd6c9ab2e4544     236161648706884        cs     0x33               51
  rdx 0x7cdef0           8183536                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6632d145e    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6632d7040    0x0000000000000001
0x5ffe88:    0x00007ff6632d10c9    0x00007ff600000002
(gdb) x/8xb 0x5ffe58
0x5ffe58:    0x5e    0x14    0x2d    0x63    0xf6    0x7f    0x00    0x00
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291032 (in hex `0x5ffe58`). That is the address: `0x5ffe58`. It copies 8 bytes from the memory at `[rsp]` into `rax`. The number is `0x7ff6632d145e`. Before, `rax` held `0x7ff6632d7170`. That old number is gone now. The memory at `[rsp]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x7ff6632d7170` and is now `0x7ff6632d145e`. `rip` was `0x7ff6632d1450` and is now `0x7ff6632d1454`. The instruction is 4 bytes long (`48 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe58`: `5e 14 2d 63 f6 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff6632d145e`.

#### Step 4 of 14, line 43: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6632d1454 <Top.Top_Read+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff6632d145e     140696202581086        r8  0x7d71e0           8221152              * rip    0x7ff6632d145e     <main.main_Next_Lin…
  rbx 0x7ff6632d7040     140696202604608        r9  0x7d36f8           8206072                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd6c9ab2e4544     236161648706884        cs     0x33               51
  rdx 0x7cdef0           8183536                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6632d7040
0x5ffe80:    0x0000000000000001    0x00007ff6632d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6632d145e`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6632d1454` and is now `0x7ff6632d145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `5e 14 2d 63 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 5 of 14, line 58: `lea rcx, [.main_Next_Line]`

*load address of this line*

```text
(gdb) x/i $rip
=> 0x7ff6632d145e <main.main_Next_Line>:    lea    rcx,[rip+0xfffffffffffffff9]        # 0x7ff6632d145e <main.main_Next_Line>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6632d145e     140696202581086        r8  0x7d71e0           8221152              * rip    0x7ff6632d1465     <main.main_Next_Lin…
  rbx 0x7ff6632d7040     140696202604608        r9  0x7d36f8           8206072                eflags 0x206              [ PF IF ]
* rcx 0x7ff6632d145e     140696202581086        r10 0xd6c9ab2e4544     236161648706884        cs     0x33               51
  rdx 0x7cdef0           8183536                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6632d7040
0x5ffe80:    0x0000000000000001    0x00007ff6632d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6632d145e` goes into `rcx`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6632d145e`. `rip` was `0x7ff6632d145e` and is now `0x7ff6632d1465`. The instruction is 7 bytes long (`48 8d 0d f9 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 14, line 59: `xor edx, edx`

*clear the answer*

```text
(gdb) x/i $rip
=> 0x7ff6632d1465 <main.main_Next_Line+7>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6632d145e     140696202581086        r8  0x7d71e0           8221152              * rip    0x7ff6632d1467     <main.main_Next_Lin…
  rbx 0x7ff6632d7040     140696202604608        r9  0x7d36f8           8206072              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6632d145e     140696202581086        r10 0xd6c9ab2e4544     236161648706884        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6632d7040
0x5ffe80:    0x0000000000000001    0x00007ff6632d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 8183536 (in hex `0x7cdef0`).
- **Registers:**  `rdx` was `0x7cdef0` and is now `0x0`. `rip` was `0x7ff6632d1465` and is now `0x7ff6632d1467`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 14, line 60: `cmp rax, rcx`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x7ff6632d1467 <main.main_Next_Line+9>:    cmp    rax,rcx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6632d145e     140696202581086        r8  0x7d71e0           8221152              * rip    0x7ff6632d146a     <main.main_Next_Lin…
  rbx 0x7ff6632d7040     140696202604608        r9  0x7d36f8           8206072                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6632d145e     140696202581086        r10 0xd6c9ab2e4544     236161648706884        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6632d7040
0x5ffe80:    0x0000000000000001    0x00007ff6632d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `rax`, which holds `0x7ff6632d145e`, with `rcx`, which holds `0x7ff6632d145e`. Secretly it subtracts: 0x7ff6632d145e − 0x7ff6632d145e = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6632d1467` and is now `0x7ff6632d146a`. The instruction is 3 bytes long (`48 39 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 14, line 61: `sete dl`

*1 if they are the same*

```text
(gdb) x/i $rip
=> 0x7ff6632d146a <main.main_Next_Line+12>:    sete   dl
(gdb) stepi
(gdb) info registers
  rax 0x7ff6632d145e     140696202581086        r8  0x7d71e0           8221152              * rip    0x7ff6632d146d     <main.main_Show>
  rbx 0x7ff6632d7040     140696202604608        r9  0x7d36f8           8206072                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6632d145e     140696202581086        r10 0xd6c9ab2e4544     236161648706884        cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6632d7040
0x5ffe80:    0x0000000000000001    0x00007ff6632d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so `dl` becomes 1.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff6632d146a` and is now `0x7ff6632d146d`. The instruction is 3 bytes long (`0f 94 c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 14, line 63: `mov edx, edx`

*load the answer*

```text
(gdb) x/i $rip
=> 0x7ff6632d146d <main.main_Show>:    mov    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6632d145e     140696202581086        r8  0x7d71e0           8221152              * rip    0x7ff6632d146f     <main.main_Show+2>
  rbx 0x7ff6632d7040     140696202604608        r9  0x7d36f8           8206072                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6632d145e     140696202581086        r10 0xd6c9ab2e4544     236161648706884        cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6632d7040
0x5ffe80:    0x0000000000000001    0x00007ff6632d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `edx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6632d146d` and is now `0x7ff6632d146f`. The instruction is 2 bytes long (`89 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 14, line 64: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6632d146f <main.main_Show+2>:    lea    rcx,[rip+0x1b8a]        # 0x7ff6632d3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6632d145e     140696202581086        r8  0x7d71e0           8221152              * rip    0x7ff6632d1476     <main.main_Show+9>
  rbx 0x7ff6632d7040     140696202604608        r9  0x7d36f8           8206072                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff6632d3000     140696202588160        r10 0xd6c9ab2e4544     236161648706884        cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6632d7040
0x5ffe80:    0x0000000000000001    0x00007ff6632d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6632d3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ff6632d145e` and is now `0x7ff6632d3000`. `rip` was `0x7ff6632d146f` and is now `0x7ff6632d1476`. The instruction is 7 bytes long (`48 8d 0d 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 14, line 65: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6632d1476 <main.main_Show+9>:    call   0x7ff6632d25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6632d147b     <main.main_Pop_Regi…
  rbx 0x7ff6632d7040     140696202604608      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x00000000007d71e0    0x00000000007d36f8
0x5ffe80:    0x0000000000000001    0x00007ff6632d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 12 (in hex `0xc`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6632d145e` and is now `0xc`. `rcx` was `0x7ff6632d3000` and is now `0x5ffdb0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x7d71e0` and is now `0x7ffffffffffffffc`. `r9` was `0x7d36f8` and is now `0x2042`. `r10` was `0xd6c9ab2e4544` and is now `0x5ffa7f`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff6632d1476` and is now `0x7ff6632d147b`. The instruction is 5 bytes long (`e8 65 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 14, line 67: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6632d147b <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6632d147d     <main.main_Pop_Regi…
  rbx 0x7ff6632d7040     140696202604608        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x00000000007d71e0    0x00000000007d36f8
0x5ffe80:    0x0000000000000001    0x00007ff6632d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 12 (in hex `0xc`).
- **Registers:**  `rax` was `0xc` and is now `0x0`. `rip` was `0x7ff6632d147b` and is now `0x7ff6632d147d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 14, line 68: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6632d147d <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6632d1481     <main.main_Pop_Regi…
  rbx 0x7ff6632d7040     140696202604608        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6632d10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6632d1490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff6632d147d` and is now `0x7ff6632d1481`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 14 of 14, line 69: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6632d1481 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6632d10c9     <__tmainCRTStartup+…
  rbx 0x7ff6632d7040     140696202604608        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6632d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6632d1490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/14xb 0x7ff6632d3000
0x7ff6632d3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x61    0x6d    0x65
0x7ff6632d3008 <__data_start__+8>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6632d10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6632d1481` and is now `0x7ff6632d10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 2d 63 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `clamp.asm`: the source code

```nasm
;
; FILE: clamp.asm
;
; DESCRIPTION:
; Keeps three numbers inside their limits.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LOWEST                        equ 0                             ; lower limit
HIGHEST                       equ 100                           ; upper limit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d becomes %d", 10, 0                              ; line for one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps a number between two limits.
;
; @details It changes only eax.
;
; @param   ecx  the number
; @param   edx  the lower limit
; @param   r8d  the upper limit
; @retval  eax  the number inside the limits
;
Clamp:
.Clamp_Start:
  mov       eax, ecx                                            ; begin with the number
.Clamp_Lower:
  cmp       eax, edx                                            ; compare with the lower limit
  jge       .Clamp_Upper                                        ; branch if it is not too small
  mov       eax, edx                                            ; take the lower limit
.Clamp_Upper:
  cmp       eax, r8d                                            ; compare with the upper limit
  jle       .Clamp_Done                                         ; branch if it is not too large
  mov       eax, r8d                                            ; take the upper limit
.Clamp_Done:
  ret                                                           ; return to caller

;
; @brief   Shows a number and what Clamp makes of it.
;
; @details A function may call other functions.
;
; @param   ecx  the number
; @retval  None
;
Try:
.Try_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       edx, LOWEST                                         ; load the lower limit
  mov       r8d, HIGHEST                                        ; load the upper limit
  call      Clamp                                               ; keep it inside
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  mov       r8d, eax                                            ; load the result
  call      printf                                              ; show it
.Try_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Tries three numbers.
;
; @details One is too small, one is right and one is too large.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, -20                                            ; load a small number
  call      Try                                                 ; show what happens
  mov       ecx, 55                                             ; load a number in between
  call      Try                                                 ; show what happens
  mov       ecx, 130                                            ; load a large number
  call      Try                                                 ; show what happens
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
| 18       | `LOWEST equ 0`              | It gives a number a name: `LOWEST` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `HIGHEST equ 100`           | It gives a number a name: `HIGHEST` means `100` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Text:`                     | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 27       | `db "%d becomes %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 33       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 45       | `Clamp:`                    | The function `Clamp` begins here. What it does: Keeps a number between two limits. |
| 46       | `.Clamp_Start:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Clamp_Start`. |
| 47       | `mov eax, ecx`              | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 48       | `.Clamp_Lower:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Clamp_Lower`. |
| 49       | `cmp eax, edx`              | It compares the number in `eax` (4 bytes) with the number in `edx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 50       | `jge .Clamp_Upper`          | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.Clamp_Upper`. If no, it simply goes on with the next line. |
| 51       | `mov eax, edx`              | It copies the number in `edx` into `eax`. `edx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 52       | `.Clamp_Upper:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Clamp_Upper`. |
| 53       | `cmp eax, r8d`              | It compares the number in `eax` (4 bytes) with the number in `r8d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 54       | `jle .Clamp_Done`           | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.Clamp_Done`. If no, it simply goes on with the next line. |
| 55       | `mov eax, r8d`              | It copies the number in `r8d` into `eax`. `r8d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 56       | `.Clamp_Done:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Clamp_Done`. |
| 57       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 67       | `Try:`                      | The function `Try` begins here. What it does: Shows a number and what Clamp makes of it. |
| 68       | `.Try_Push_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Try_Push_Registers`. |
| 69       | `push rbx`                  | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 70       | `sub rsp, 32`               | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 71       | `mov ebx, ecx`              | It copies the number in `ecx` into `ebx`. `ecx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 72       | `mov edx, LOWEST`           | It puts the number `LOWEST` (that is 0) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 73       | `mov r8d, HIGHEST`          | It puts the number `HIGHEST` (that is 100) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 74       | `call Clamp`                | It calls the function `Clamp`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Clamp`. When `Clamp` is done, its `ret` comes back to the next line. What `Clamp` does: Keeps a number between two limits. |
| 75       | `lea rcx, [Text]`           | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 76       | `mov edx, ebx`              | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 77       | `mov r8d, eax`              | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 78       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 79       | `.Try_Pop_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Try_Pop_Registers`. |
| 80       | `add rsp, 32`               | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 81       | `pop rbx`                   | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 82       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 92       | `main:`                     | The function `main` begins here. What it does: Tries three numbers. |
| 93       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 94       | `sub rsp, 40`               | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 95       | `mov ecx, -20`              | It puts the number -20 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 96       | `call Try`                  | It calls the function `Try`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Try`. When `Try` is done, its `ret` comes back to the next line. What `Try` does: Shows a number and what Clamp makes of it. |
| 97       | `mov ecx, 55`               | It puts the number 55 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 98       | `call Try`                  | It calls the function `Try`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Try`. When `Try` is done, its `ret` comes back to the next line. What `Try` does: Shows a number and what Clamp makes of it. |
| 99       | `mov ecx, 130`              | It puts the number 130 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 100      | `call Try`                  | It calls the function `Try`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Try`. When `Try` is done, its `ret` comes back to the next line. What `Try` does: Shows a number and what Clamp makes of it. |
| 101      | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 102      | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 103      | `add rsp, 40`               | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 104      | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `clamp` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK035
PS> nasm -f win64 clamp.asm
PS> gcc clamp.obj -o clamp.exe
PS> gdb -q .\clamp.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff61ed2148f in main ()
(gdb) x/i $rip
=> 0x7ff61ed2148f <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 35 clamp
```

#### Step 1 of 69, line 94: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed2148f <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff61ed27170     140695055790448        r8  0x1071e0           1077728              * rip    0x7ff61ed21493     <main+4>
  rbx 0x7ff61ed27040     140695055790144        r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0xfdef0            1040112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff61ed2148f` and is now `0x7ff61ed21493`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 69, line 95: `mov ecx, -20`

*load a small number*

```text
(gdb) x/i $rip
=> 0x7ff61ed21493 <main+4>:    mov    ecx,0xffffffec
(gdb) stepi
(gdb) info registers
  rax 0x7ff61ed27170     140695055790448        r8  0x1071e0           1077728              * rip    0x7ff61ed21498     <main+9>
  rbx 0x7ff61ed27040     140695055790144        r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
* rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0xfdef0            1040112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffec` into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0xffffffec`. `rip` was `0x7ff61ed21493` and is now `0x7ff61ed21498`. The instruction is 5 bytes long (`b9 ec ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 69, line 96: `call Try`

*show what happens*

```text
(gdb) x/i $rip
=> 0x7ff61ed21498 <main+9>:    call   0x7ff61ed21461 <Try.Try_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff61ed27170     140695055790448        r8  0x1071e0           1077728              * rip    0x7ff61ed21461     <Try.Try_Push_Regis…
  rbx 0x7ff61ed27040     140695055790144        r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0xfdef0            1040112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff61ed2149d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff61ed27040    0x0000000000000001
0x5ffe88:    0x00007ff61ed210c9    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff61ed2149d`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Try`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff61ed21498` and is now `0x7ff61ed21461`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `9d 14 d2 1e f6 7f 00 00`. As a number that is `0x7ff61ed2149d`.

#### Step 4 of 69, line 69: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed21461 <Try.Try_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff61ed27170     140695055790448        r8  0x1071e0           1077728              * rip    0x7ff61ed21462     <Try.Try_Push_Regis…
  rbx 0x7ff61ed27040     140695055790144        r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0xfdef0            1040112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed2149d
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff61ed27040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff61ed21461` and is now `0x7ff61ed21462`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 d2 1e f6 7f 00 00`. As a number that is `0x7ff61ed27040`.

#### Step 5 of 69, line 70: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed21462 <Try.Try_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff61ed27170     140695055790448        r8  0x1071e0           1077728              * rip    0x7ff61ed21466     <Try.Try_Push_Regis…
  rbx 0x7ff61ed27040     140695055790144        r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0xfdef0            1040112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed2149d
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff61ed21462` and is now `0x7ff61ed21466`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 6 of 69, line 71: `mov ebx, ecx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff61ed21466 <Try.Try_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff61ed27170     140695055790448        r8  0x1071e0           1077728              * rip    0x7ff61ed21468     <Try.Try_Push_Regis…
* rbx 0xffffffec         4294967276             r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0xfdef0            1040112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed2149d
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `0xffffffec` (with a sign that is -20). Before, `ebx` held `0x1ed27040`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff61ed27040` and is now `0xffffffec`. `rip` was `0x7ff61ed21466` and is now `0x7ff61ed21468`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 69, line 72: `mov edx, LOWEST`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed21468 <Try.Try_Push_Registers+7>:    mov    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff61ed27170     140695055790448        r8  0x1071e0           1077728              * rip    0x7ff61ed2146d     <Try.Try_Push_Regis…
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed2149d
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `edx`. That fills 4 bytes. Before, `edx` held `0xfdef0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xfdef0` and is now `0x0`. `rip` was `0x7ff61ed21468` and is now `0x7ff61ed2146d`. The instruction is 5 bytes long (`ba 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 69, line 73: `mov r8d, HIGHEST`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed2146d <Try.Try_Push_Registers+12>:    mov    r8d,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff61ed27170     140695055790448      * r8  0x64               100                  * rip    0x7ff61ed21473     <Try.Try_Push_Regis…
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed2149d
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 100 (in hex `0x64`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x1071e0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1071e0` and is now `0x64`. `rip` was `0x7ff61ed2146d` and is now `0x7ff61ed21473`. The instruction is 6 bytes long (`41 b8 64 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 69, line 74: `call Clamp`

*keep it inside*

```text
(gdb) x/i $rip
=> 0x7ff61ed21473 <Try.Try_Push_Registers+18>:    call   0x7ff61ed21450 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff61ed27170     140695055790448        r8  0x64               100                  * rip    0x7ff61ed21450     <Clamp.Clamp_Start>
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed2149d    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff61ed21478`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe28`. `rip` was `0x7ff61ed21473` and is now `0x7ff61ed21450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe28`, holds `78 14 d2 1e f6 7f 00 00`. As a number that is `0x7ff61ed21478`.

#### Step 10 of 69, line 47: `mov eax, ecx`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x7ff61ed21450 <Clamp.Clamp_Start>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0xffffffec         4294967276             r8  0x64               100                  * rip    0x7ff61ed21452     <Clamp.Clamp_Lower>
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed2149d    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is `0xffffffec` (with a sign that is -20). Before, `eax` held `0x1ed27170`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff61ed27170` and is now `0xffffffec`. `rip` was `0x7ff61ed21450` and is now `0x7ff61ed21452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 69, line 49: `cmp eax, edx`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed21452 <Clamp.Clamp_Lower>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0xffffffec         4294967276             r8  0x64               100                  * rip    0x7ff61ed21454     <Clamp.Clamp_Lower+…
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648              * eflags 0x282              [ SF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed2149d    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds `0xffffffec` (with a sign that is -20), with `edx`, which holds `0`. Secretly it subtracts: -20 − 0 = -20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff61ed21452` and is now `0x7ff61ed21454`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 69, line 50: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x7ff61ed21454 <Clamp.Clamp_Lower+2>:    jge    0x7ff61ed21458 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0xffffffec         4294967276             r8  0x64               100                  * rip    0x7ff61ed21456     <Clamp.Clamp_Lower+…
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648                eflags 0x282              [ SF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed2149d    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff61ed21454` and is now `0x7ff61ed21456`. The instruction is 2 bytes long (`7d 02`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 69, line 51: `mov eax, edx`

*take the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed21456 <Clamp.Clamp_Lower+4>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x64               100                  * rip    0x7ff61ed21458     <Clamp.Clamp_Upper>
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648                eflags 0x282              [ SF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed2149d    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is `0`. Before, `eax` held `0xffffffec` (with a sign that is -20). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xffffffec` and is now `0x0`. `rip` was `0x7ff61ed21456` and is now `0x7ff61ed21458`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 69, line 53: `cmp eax, r8d`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed21458 <Clamp.Clamp_Upper>:    cmp    eax,r8d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff61ed2145b     <Clamp.Clamp_Upper+…
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed2149d    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds `0`, with `r8d`, which holds 100 (in hex `0x64`). Secretly it subtracts: 0 − 100 = -100. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff61ed21458` and is now `0x7ff61ed2145b`. The instruction is 3 bytes long (`44 39 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 69, line 54: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x7ff61ed2145b <Clamp.Clamp_Upper+3>:    jle    0x7ff61ed21460 <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff61ed21460     <Clamp.Clamp_Done>
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed2149d    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff61ed2145b` and is now `0x7ff61ed21460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 69, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff61ed21460 <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff61ed21478     <Try.Try_Push_Regis…
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0xffffffec         4294967276             r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed2149d
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff61ed21478`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe30`. `rip` was `0x7ff61ed21460` and is now `0x7ff61ed21478`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe28`. There stood `78 14 d2 1e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 17 of 69, line 75: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff61ed21478 <Try.Try_Push_Registers+23>:    lea    rcx,[rip+0x1b81]        # 0x7ff61ed23000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff61ed2147f     <Try.Try_Push_Regis…
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648                eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff61ed23000     140695055773696        r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed2149d
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61ed23000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0xffffffec` and is now `0x7ff61ed23000`. `rip` was `0x7ff61ed21478` and is now `0x7ff61ed2147f`. The instruction is 7 bytes long (`48 8d 0d 81 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 69, line 76: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff61ed2147f <Try.Try_Push_Registers+30>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff61ed21481     <Try.Try_Push_Regis…
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff61ed23000     140695055773696        r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
* rdx 0xffffffec         4294967276             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed2149d
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0xffffffec` (with a sign that is -20). Before, `edx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xffffffec`. `rip` was `0x7ff61ed2147f` and is now `0x7ff61ed21481`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 69, line 77: `mov r8d, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x7ff61ed21481 <Try.Try_Push_Registers+32>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x0                0                    * rip    0x7ff61ed21484     <Try.Try_Push_Regis…
  rbx 0xffffffec         4294967276             r9  0x1036f8           1062648                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff61ed23000     140695055773696        r10 0x6b97e4a5e0cd     118300120309965        cs     0x33               51
  rdx 0xffffffec         4294967276             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed2149d
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `0`. Before, `r8d` held 100 (in hex `0x64`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x64` and is now `0x0`. `rip` was `0x7ff61ed21481` and is now `0x7ff61ed21484`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 69, line 78: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff61ed21484 <Try.Try_Push_Registers+35>:    call   0x7ff61ed22600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xe                14                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed21489     <Try.Try_Pop_Regist…
  rbx 0xffffffec         4294967276           * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816              * r10 0x5ffa4f           6289999                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000ffffffec
0x5ffe40:    0x0000000000000000    0x00000000001036f8
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed2149d
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xe`. `rcx` was `0x7ff61ed23000` and is now `0x5ffd80`. `rdx` was `0xffffffec` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x1036f8` and is now `0x2042`. `r10` was `0x6b97e4a5e0cd` and is now `0x5ffa4f`. `r11` was `0x5ffe88` and is now `0x5ffc80`. `rip` was `0x7ff61ed21484` and is now `0x7ff61ed21489`. The instruction is 5 bytes long (`e8 77 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 69, line 80: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed21489 <Try.Try_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed2148d     <Try.Try_Pop_Regist…
  rbx 0xffffffec         4294967276             r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed2149d
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 32 = 6291024 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe50`. `rip` was `0x7ff61ed21489` and is now `0x7ff61ed2148d`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 69, line 81: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed2148d <Try.Try_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed2148e     <Try.Try_Pop_Regist…
* rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff61ed2149d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff61ed27040    0x0000000000000001
0x5ffe88:    0x00007ff61ed210c9    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff61ed27040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0xffffffec` and is now `0x7ff61ed27040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff61ed2148d` and is now `0x7ff61ed2148e`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 d2 1e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 69, line 82: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff61ed2148e <Try.Try_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed2149d     <main+14>
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff61ed2149d`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff61ed2148e` and is now `0x7ff61ed2149d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `9d 14 d2 1e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 69, line 97: `mov ecx, 55`

*load a number in between*

```text
(gdb) x/i $rip
=> 0x7ff61ed2149d <main+14>:    mov    ecx,0x37
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed214a2     <main+19>
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 55 (in hex `0x37`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd80`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd80` and is now `0x37`. `rip` was `0x7ff61ed2149d` and is now `0x7ff61ed214a2`. The instruction is 5 bytes long (`b9 37 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 69, line 98: `call Try`

*show what happens*

```text
(gdb) x/i $rip
=> 0x7ff61ed214a2 <main+19>:    call   0x7ff61ed21461 <Try.Try_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed21461     <Try.Try_Push_Regis…
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff61ed214a7    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff61ed27040    0x0000000000000001
0x5ffe88:    0x00007ff61ed210c9    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff61ed214a7`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Try`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff61ed214a2` and is now `0x7ff61ed21461`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `a7 14 d2 1e f6 7f 00 00`. As a number that is `0x7ff61ed214a7`.

#### Step 26 of 69, line 69: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed21461 <Try.Try_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed21462     <Try.Try_Push_Regis…
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214a7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff61ed27040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff61ed21461` and is now `0x7ff61ed21462`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 d2 1e f6 7f 00 00`. As a number that is `0x7ff61ed27040`.

#### Step 27 of 69, line 70: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed21462 <Try.Try_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed21466     <Try.Try_Push_Regis…
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000ffffffec
0x5ffe40:    0x0000000000000000    0x00000000001036f8
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214a7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff61ed21462` and is now `0x7ff61ed21466`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 69, line 71: `mov ebx, ecx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff61ed21466 <Try.Try_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed21468     <Try.Try_Push_Regis…
* rbx 0x37               55                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000ffffffec
0x5ffe40:    0x0000000000000000    0x00000000001036f8
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214a7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 55 (in hex `0x37`). Before, `ebx` held `0x1ed27040`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff61ed27040` and is now `0x37`. `rip` was `0x7ff61ed21466` and is now `0x7ff61ed21468`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 69, line 72: `mov edx, LOWEST`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed21468 <Try.Try_Push_Registers+7>:    mov    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed2146d     <Try.Try_Push_Regis…
  rbx 0x37               55                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000ffffffec
0x5ffe40:    0x0000000000000000    0x00000000001036f8
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214a7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff61ed21468` and is now `0x7ff61ed2146d`. The instruction is 5 bytes long (`ba 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 69, line 73: `mov r8d, HIGHEST`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed2146d <Try.Try_Push_Registers+12>:    mov    r8d,0x64
(gdb) stepi
(gdb) info registers
  rax 0xe                14                   * r8  0x64               100                  * rip    0x7ff61ed21473     <Try.Try_Push_Regis…
  rbx 0x37               55                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000ffffffec
0x5ffe40:    0x0000000000000000    0x00000000001036f8
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214a7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 100 (in hex `0x64`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x64`. `rip` was `0x7ff61ed2146d` and is now `0x7ff61ed21473`. The instruction is 6 bytes long (`41 b8 64 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 69, line 74: `call Clamp`

*keep it inside*

```text
(gdb) x/i $rip
=> 0x7ff61ed21473 <Try.Try_Push_Registers+18>:    call   0x7ff61ed21450 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x64               100                  * rip    0x7ff61ed21450     <Clamp.Clamp_Start>
  rbx 0x37               55                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000ffffffec    0x0000000000000000
0x5ffe48:    0x00000000001036f8    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214a7    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff61ed21478`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe28`. `rip` was `0x7ff61ed21473` and is now `0x7ff61ed21450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe28`, holds `78 14 d2 1e f6 7f 00 00`. As a number that is `0x7ff61ed21478`.

#### Step 32 of 69, line 47: `mov eax, ecx`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x7ff61ed21450 <Clamp.Clamp_Start>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x37               55                     r8  0x64               100                  * rip    0x7ff61ed21452     <Clamp.Clamp_Lower>
  rbx 0x37               55                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000ffffffec    0x0000000000000000
0x5ffe48:    0x00000000001036f8    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214a7    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 55 (in hex `0x37`). Before, `eax` held 14 (in hex `0xe`). That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xe` and is now `0x37`. `rip` was `0x7ff61ed21450` and is now `0x7ff61ed21452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 69, line 49: `cmp eax, edx`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed21452 <Clamp.Clamp_Lower>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x64               100                  * rip    0x7ff61ed21454     <Clamp.Clamp_Lower+…
  rbx 0x37               55                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000ffffffec    0x0000000000000000
0x5ffe48:    0x00000000001036f8    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214a7    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 55 (in hex `0x37`), with `edx`, which holds `0`. Secretly it subtracts: 55 − 0 = 55. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff61ed21452` and is now `0x7ff61ed21454`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 69, line 50: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x7ff61ed21454 <Clamp.Clamp_Lower+2>:    jge    0x7ff61ed21458 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x64               100                  * rip    0x7ff61ed21458     <Clamp.Clamp_Upper>
  rbx 0x37               55                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000ffffffec    0x0000000000000000
0x5ffe48:    0x00000000001036f8    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214a7    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Upper`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff61ed21454` and is now `0x7ff61ed21458`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 69, line 53: `cmp eax, r8d`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed21458 <Clamp.Clamp_Upper>:    cmp    eax,r8d
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x64               100                  * rip    0x7ff61ed2145b     <Clamp.Clamp_Upper+…
  rbx 0x37               55                     r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000ffffffec    0x0000000000000000
0x5ffe48:    0x00000000001036f8    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214a7    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 55 (in hex `0x37`), with `r8d`, which holds 100 (in hex `0x64`). Secretly it subtracts: 55 − 100 = -45. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff61ed21458` and is now `0x7ff61ed2145b`. The instruction is 3 bytes long (`44 39 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 69, line 54: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x7ff61ed2145b <Clamp.Clamp_Upper+3>:    jle    0x7ff61ed21460 <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x64               100                  * rip    0x7ff61ed21460     <Clamp.Clamp_Done>
  rbx 0x37               55                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x00000000ffffffec    0x0000000000000000
0x5ffe48:    0x00000000001036f8    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214a7    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff61ed2145b` and is now `0x7ff61ed21460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 69, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff61ed21460 <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x64               100                  * rip    0x7ff61ed21478     <Try.Try_Push_Regis…
  rbx 0x37               55                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x37               55                     r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000ffffffec
0x5ffe40:    0x0000000000000000    0x00000000001036f8
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214a7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff61ed21478`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe30`. `rip` was `0x7ff61ed21460` and is now `0x7ff61ed21478`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe28`. There stood `78 14 d2 1e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 38 of 69, line 75: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff61ed21478 <Try.Try_Push_Registers+23>:    lea    rcx,[rip+0x1b81]        # 0x7ff61ed23000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x64               100                  * rip    0x7ff61ed2147f     <Try.Try_Push_Regis…
  rbx 0x37               55                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff61ed23000     140695055773696        r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000ffffffec
0x5ffe40:    0x0000000000000000    0x00000000001036f8
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214a7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61ed23000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x37` and is now `0x7ff61ed23000`. `rip` was `0x7ff61ed21478` and is now `0x7ff61ed2147f`. The instruction is 7 bytes long (`48 8d 0d 81 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 69, line 76: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff61ed2147f <Try.Try_Push_Registers+30>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x64               100                  * rip    0x7ff61ed21481     <Try.Try_Push_Regis…
  rbx 0x37               55                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff61ed23000     140695055773696        r10 0x5ffa4f           6289999                cs     0x33               51
* rdx 0x37               55                     r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000ffffffec
0x5ffe40:    0x0000000000000000    0x00000000001036f8
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214a7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 55 (in hex `0x37`). Before, `edx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x37`. `rip` was `0x7ff61ed2147f` and is now `0x7ff61ed21481`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 69, line 77: `mov r8d, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x7ff61ed21481 <Try.Try_Push_Registers+32>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x37               55                   * r8  0x37               55                   * rip    0x7ff61ed21484     <Try.Try_Push_Regis…
  rbx 0x37               55                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff61ed23000     140695055773696        r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x37               55                     r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000ffffffec
0x5ffe40:    0x0000000000000000    0x00000000001036f8
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214a7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 55 (in hex `0x37`). Before, `r8d` held 100 (in hex `0x64`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x64` and is now `0x37`. `rip` was `0x7ff61ed21481` and is now `0x7ff61ed21484`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 69, line 78: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff61ed21484 <Try.Try_Push_Registers+35>:    call   0x7ff61ed22600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xe                14                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed21489     <Try.Try_Pop_Regist…
  rbx 0x37               55                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816              * r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000037
0x5ffe40:    0x0000000000000037    0x0000000000002042
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214a7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x37` and is now `0xe`. `rcx` was `0x7ff61ed23000` and is now `0x5ffd80`. `rdx` was `0x37` and is now `0x10000`. `r8` was `0x37` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa4f` and is now `0x5ffa4e`. `rip` was `0x7ff61ed21484` and is now `0x7ff61ed21489`. The instruction is 5 bytes long (`e8 77 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 69, line 80: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed21489 <Try.Try_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed2148d     <Try.Try_Pop_Regist…
  rbx 0x37               55                     r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214a7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 32 = 6291024 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe50`. `rip` was `0x7ff61ed21489` and is now `0x7ff61ed2148d`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 43 of 69, line 81: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed2148d <Try.Try_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed2148e     <Try.Try_Pop_Regist…
* rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff61ed214a7    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff61ed27040    0x0000000000000001
0x5ffe88:    0x00007ff61ed210c9    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff61ed27040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x37` and is now `0x7ff61ed27040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff61ed2148d` and is now `0x7ff61ed2148e`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 d2 1e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 69, line 82: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff61ed2148e <Try.Try_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed214a7     <main+24>
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff61ed214a7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff61ed2148e` and is now `0x7ff61ed214a7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `a7 14 d2 1e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 69, line 99: `mov ecx, 130`

*load a large number*

```text
(gdb) x/i $rip
=> 0x7ff61ed214a7 <main+24>:    mov    ecx,0x82
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed214ac     <main+29>
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 130 (in hex `0x82`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd80`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd80` and is now `0x82`. `rip` was `0x7ff61ed214a7` and is now `0x7ff61ed214ac`. The instruction is 5 bytes long (`b9 82 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 69, line 100: `call Try`

*show what happens*

```text
(gdb) x/i $rip
=> 0x7ff61ed214ac <main+29>:    call   0x7ff61ed21461 <Try.Try_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed21461     <Try.Try_Push_Regis…
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff61ed214b1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff61ed27040    0x0000000000000001
0x5ffe88:    0x00007ff61ed210c9    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff61ed214b1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Try`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff61ed214ac` and is now `0x7ff61ed21461`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `b1 14 d2 1e f6 7f 00 00`. As a number that is `0x7ff61ed214b1`.

#### Step 47 of 69, line 69: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed21461 <Try.Try_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed21462     <Try.Try_Push_Regis…
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214b1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff61ed27040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff61ed21461` and is now `0x7ff61ed21462`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 d2 1e f6 7f 00 00`. As a number that is `0x7ff61ed27040`.

#### Step 48 of 69, line 70: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed21462 <Try.Try_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed21466     <Try.Try_Push_Regis…
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000037
0x5ffe40:    0x0000000000000037    0x0000000000002042
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214b1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff61ed21462` and is now `0x7ff61ed21466`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 49 of 69, line 71: `mov ebx, ecx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff61ed21466 <Try.Try_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed21468     <Try.Try_Push_Regis…
* rbx 0x82               130                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000037
0x5ffe40:    0x0000000000000037    0x0000000000002042
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214b1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 130 (in hex `0x82`). Before, `ebx` held `0x1ed27040`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff61ed27040` and is now `0x82`. `rip` was `0x7ff61ed21466` and is now `0x7ff61ed21468`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 69, line 72: `mov edx, LOWEST`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed21468 <Try.Try_Push_Registers+7>:    mov    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed2146d     <Try.Try_Push_Regis…
  rbx 0x82               130                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000037
0x5ffe40:    0x0000000000000037    0x0000000000002042
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214b1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff61ed21468` and is now `0x7ff61ed2146d`. The instruction is 5 bytes long (`ba 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 69, line 73: `mov r8d, HIGHEST`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed2146d <Try.Try_Push_Registers+12>:    mov    r8d,0x64
(gdb) stepi
(gdb) info registers
  rax 0xe                14                   * r8  0x64               100                  * rip    0x7ff61ed21473     <Try.Try_Push_Regis…
  rbx 0x82               130                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000037
0x5ffe40:    0x0000000000000037    0x0000000000002042
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214b1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 100 (in hex `0x64`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x64`. `rip` was `0x7ff61ed2146d` and is now `0x7ff61ed21473`. The instruction is 6 bytes long (`41 b8 64 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 69, line 74: `call Clamp`

*keep it inside*

```text
(gdb) x/i $rip
=> 0x7ff61ed21473 <Try.Try_Push_Registers+18>:    call   0x7ff61ed21450 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x64               100                  * rip    0x7ff61ed21450     <Clamp.Clamp_Start>
  rbx 0x82               130                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x0000000000000037    0x0000000000000037
0x5ffe48:    0x0000000000002042    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214b1    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff61ed21478`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe28`. `rip` was `0x7ff61ed21473` and is now `0x7ff61ed21450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe28`, holds `78 14 d2 1e f6 7f 00 00`. As a number that is `0x7ff61ed21478`.

#### Step 53 of 69, line 47: `mov eax, ecx`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x7ff61ed21450 <Clamp.Clamp_Start>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x82               130                    r8  0x64               100                  * rip    0x7ff61ed21452     <Clamp.Clamp_Lower>
  rbx 0x82               130                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x0000000000000037    0x0000000000000037
0x5ffe48:    0x0000000000002042    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214b1    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 130 (in hex `0x82`). Before, `eax` held 14 (in hex `0xe`). That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xe` and is now `0x82`. `rip` was `0x7ff61ed21450` and is now `0x7ff61ed21452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 69, line 49: `cmp eax, edx`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed21452 <Clamp.Clamp_Lower>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0x82               130                    r8  0x64               100                  * rip    0x7ff61ed21454     <Clamp.Clamp_Lower+…
  rbx 0x82               130                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x0000000000000037    0x0000000000000037
0x5ffe48:    0x0000000000002042    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214b1    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 130 (in hex `0x82`), with `edx`, which holds `0`. Secretly it subtracts: 130 − 0 = 130. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff61ed21452` and is now `0x7ff61ed21454`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 69, line 50: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x7ff61ed21454 <Clamp.Clamp_Lower+2>:    jge    0x7ff61ed21458 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0x82               130                    r8  0x64               100                  * rip    0x7ff61ed21458     <Clamp.Clamp_Upper>
  rbx 0x82               130                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x0000000000000037    0x0000000000000037
0x5ffe48:    0x0000000000002042    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214b1    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Upper`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff61ed21454` and is now `0x7ff61ed21458`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 69, line 53: `cmp eax, r8d`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed21458 <Clamp.Clamp_Upper>:    cmp    eax,r8d
(gdb) stepi
(gdb) info registers
  rax 0x82               130                    r8  0x64               100                  * rip    0x7ff61ed2145b     <Clamp.Clamp_Upper+…
  rbx 0x82               130                    r9  0x2042             8258                 * eflags 0x216              [ PF AF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x0000000000000037    0x0000000000000037
0x5ffe48:    0x0000000000002042    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214b1    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 130 (in hex `0x82`), with `r8d`, which holds 100 (in hex `0x64`). Secretly it subtracts: 130 − 100 = 30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff61ed21458` and is now `0x7ff61ed2145b`. The instruction is 3 bytes long (`44 39 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 69, line 54: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x7ff61ed2145b <Clamp.Clamp_Upper+3>:    jle    0x7ff61ed21460 <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x82               130                    r8  0x64               100                  * rip    0x7ff61ed2145d     <Clamp.Clamp_Upper+…
  rbx 0x82               130                    r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x0000000000000037    0x0000000000000037
0x5ffe48:    0x0000000000002042    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214b1    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff61ed2145b` and is now `0x7ff61ed2145d`. The instruction is 2 bytes long (`7e 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 69, line 55: `mov eax, r8d`

*take the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff61ed2145d <Clamp.Clamp_Upper+5>:    mov    eax,r8d
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r8  0x64               100                  * rip    0x7ff61ed21460     <Clamp.Clamp_Done>
  rbx 0x82               130                    r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff61ed21478    0x00007ffd15fe98c0
0x5ffe38:    0x0000000000000037    0x0000000000000037
0x5ffe48:    0x0000000000002042    0x00007ff61ed27040
0x5ffe58:    0x00007ff61ed214b1    0x00007ffd15fe9e20
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r8d` into `eax`. The number is 100 (in hex `0x64`). Before, `eax` held 130 (in hex `0x82`). That old number is gone now. `r8d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x82` and is now `0x64`. `rip` was `0x7ff61ed2145d` and is now `0x7ff61ed21460`. The instruction is 3 bytes long (`44 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 69, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff61ed21460 <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff61ed21478     <Try.Try_Push_Regis…
  rbx 0x82               130                    r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x82               130                    r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000037
0x5ffe40:    0x0000000000000037    0x0000000000002042
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214b1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff61ed21478`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe30`. `rip` was `0x7ff61ed21460` and is now `0x7ff61ed21478`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe28`. There stood `78 14 d2 1e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 60 of 69, line 75: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff61ed21478 <Try.Try_Push_Registers+23>:    lea    rcx,[rip+0x1b81]        # 0x7ff61ed23000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff61ed2147f     <Try.Try_Push_Regis…
  rbx 0x82               130                    r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
* rcx 0x7ff61ed23000     140695055773696        r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000037
0x5ffe40:    0x0000000000000037    0x0000000000002042
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214b1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61ed23000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x82` and is now `0x7ff61ed23000`. `rip` was `0x7ff61ed21478` and is now `0x7ff61ed2147f`. The instruction is 7 bytes long (`48 8d 0d 81 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 69, line 76: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff61ed2147f <Try.Try_Push_Registers+30>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff61ed21481     <Try.Try_Push_Regis…
  rbx 0x82               130                    r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x7ff61ed23000     140695055773696        r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x82               130                    r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000037
0x5ffe40:    0x0000000000000037    0x0000000000002042
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214b1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 130 (in hex `0x82`). Before, `edx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x82`. `rip` was `0x7ff61ed2147f` and is now `0x7ff61ed21481`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 69, line 77: `mov r8d, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x7ff61ed21481 <Try.Try_Push_Registers+32>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff61ed21484     <Try.Try_Push_Regis…
  rbx 0x82               130                    r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x7ff61ed23000     140695055773696        r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x82               130                    r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000037
0x5ffe40:    0x0000000000000037    0x0000000000002042
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214b1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 100 (in hex `0x64`). The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff61ed21481` and is now `0x7ff61ed21484`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 69, line 78: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff61ed21484 <Try.Try_Push_Registers+35>:    call   0x7ff61ed22600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x10               16                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed21489     <Try.Try_Pop_Regist…
  rbx 0x82               130                    r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816              * r10 0x5ffa4d           6289997                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000082
0x5ffe40:    0x0000000000000064    0x0000000000002042
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214b1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x64` and is now `0x10`. `rcx` was `0x7ff61ed23000` and is now `0x5ffd80`. `rdx` was `0x82` and is now `0x10000`. `r8` was `0x64` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa4e` and is now `0x5ffa4d`. `rip` was `0x7ff61ed21484` and is now `0x7ff61ed21489`. The instruction is 5 bytes long (`e8 77 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 69, line 80: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed21489 <Try.Try_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed2148d     <Try.Try_Pop_Regist…
  rbx 0x82               130                    r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4d           6289997                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61ed27040    0x00007ff61ed214b1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 32 = 6291024 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe50`. `rip` was `0x7ff61ed21489` and is now `0x7ff61ed2148d`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 65 of 69, line 81: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed2148d <Try.Try_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed2148e     <Try.Try_Pop_Regist…
* rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4d           6289997                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff61ed214b1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff61ed27040    0x0000000000000001
0x5ffe88:    0x00007ff61ed210c9    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff61ed27040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x82` and is now `0x7ff61ed27040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff61ed2148d` and is now `0x7ff61ed2148e`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 d2 1e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 66 of 69, line 82: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff61ed2148e <Try.Try_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed214b1     <main.main_Pop_Regi…
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4d           6289997                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff61ed214b1`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff61ed2148e` and is now `0x7ff61ed214b1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `b1 14 d2 1e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 67 of 69, line 102: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff61ed214b1 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed214b3     <main.main_Pop_Regi…
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4d           6289997                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61ed27040
0x5ffe80:    0x0000000000000001    0x00007ff61ed210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 16 (in hex `0x10`).
- **Registers:**  `rax` was `0x10` and is now `0x0`. `rip` was `0x7ff61ed214b1` and is now `0x7ff61ed214b3`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 69, line 103: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff61ed214b3 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed214b7     <main.main_Pop_Regi…
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4d           6289997                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff61ed210c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff61ed214c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff61ed214b3` and is now `0x7ff61ed214b7`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 69 of 69, line 104: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff61ed214b7 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61ed210c9     <__tmainCRTStartup+…
  rbx 0x7ff61ed27040     140695055790144        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4d           6289997                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff61ed27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff61ed214c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/15xb 0x7ff61ed23000
0x7ff61ed23000 <__data_start__>:    0x25    0x64    0x20    0x62    0x65    0x63    0x6f    0x6d
0x7ff61ed23008 <__data_start__+8>:    0x65    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff61ed210c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff61ed214b7` and is now `0x7ff61ed210c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 d2 1e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [25-functions.pdf](../textbook/steps/25-functions.pdf) shows the steps of the other programs of this chapter, too: `apart` (11), `broken` (7), `cube` (9), `fixed` (6), `gaps` (13), `hit` (25), `order` (9), `trace` (15).

[Back to Week 35](WEEK035.md)
