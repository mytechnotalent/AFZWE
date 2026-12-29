# Week 26a: Every Line and Every Step in GDB

This is the second notebook of [Week 26](WEEK026.md), *Multiplying: imul, mul and Results in Two Registers*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `wide.asm`: the source code

```nasm
;
; FILE: wide.asm
;
; DESCRIPTION:
; Multiplies two large numbers in three ways.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LARGE                         equ 3000000000                    ; a number near the end of 32 bits

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Short:
  db        "imul eax   %u", 10, 0                              ; line for 32 bits
Text_Pair:
  db        "mul        %08X %08X", 10, 0                       ; line for the two halves
Text_Long:
  db        "imul rax   %llu", 10, 0                            ; line for 64 bits

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies 3,000,000,000 by 4.
;
; @details 32 bits are too few, two times 32 bits or 64 bits are enough.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Short:
  lea       rcx, [Text_Short]                                   ; load address of the line
  mov       eax, LARGE                                          ; load the large number
  imul      eax, eax, 4                                         ; multiply, the front is lost
  mov       edx, eax                                            ; load the result
  call      printf                                              ; show it
.main_Pair:
  mov       eax, LARGE                                          ; load the large number
  mov       ecx, 4                                              ; load 4
  mul       ecx                                                 ; multiply into edx and eax
  mov       r8d, eax                                            ; load the lower half
  lea       rcx, [Text_Pair]                                    ; load address of the line
  call      printf                                              ; show both
.main_Long:
  lea       rcx, [Text_Long]                                    ; load address of the line
  mov       eax, LARGE                                          ; load the large number
  imul      rax, rax, 4                                         ; multiply with 64 bits
  mov       rdx, rax                                            ; load the result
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
| 18       | `LARGE equ 3000000000`      | It gives a number a name: `LARGE` means `3000000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Text_Short:`               | A name for the memory that follows. In the code, `Text_Short` is the address of its first byte, and `[Text_Short]` is what lies there. |
| 26       | `db "imul eax %u", 10, 0`   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Pair:`                | A name for the memory that follows. In the code, `Text_Pair` is the address of its first byte, and `[Text_Pair]` is what lies there. |
| 28       | `db "mul %08X %08X", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Long:`                | A name for the memory that follows. In the code, `Text_Long` is the address of its first byte, and `[Text_Long]` is what lies there. |
| 30       | `db "imul rax %llu", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 36       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 46       | `main:`                     | The function `main` begins here. What it does: Multiplies 3,000,000,000 by 4. |
| 47       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 48       | `sub rsp, 40`               | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 49       | `.main_Short:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Short`. |
| 50       | `lea rcx, [Text_Short]`     | It works out the address of `Text_Short` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 51       | `mov eax, LARGE`            | It puts the number `LARGE` (that is 3000000000) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 52       | `imul eax, eax, 4`          | It multiplies the number in `eax` by 4 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 53       | `mov edx, eax`              | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 54       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 55       | `.main_Pair:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pair`. |
| 56       | `mov eax, LARGE`            | It puts the number `LARGE` (that is 3000000000) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 57       | `mov ecx, 4`                | It puts the number 4 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 58       | `mul ecx`                   | It multiplies `eax` by the number in `ecx`. The product can be twice as long, so it needs two registers: the lower half goes into `eax`, the upper half into `edx`. The old number in `edx` is gone. |
| 59       | `mov r8d, eax`              | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 60       | `lea rcx, [Text_Pair]`      | It works out the address of `Text_Pair` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 62       | `.main_Long:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Long`. |
| 63       | `lea rcx, [Text_Long]`      | It works out the address of `Text_Long` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `mov eax, LARGE`            | It puts the number `LARGE` (that is 3000000000) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 65       | `imul rax, rax, 4`          | It multiplies the number in `rax` by 4 and puts the product into `rax`. CF and OF become 1 if the product does not fit. |
| 66       | `mov rdx, rax`              | It copies the number in `rax` into `rdx`. `rax` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 67       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 68       | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 69       | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `add rsp, 40`               | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 71       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `wide` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK026
PS> nasm -f win64 wide.asm
PS> gcc wide.obj -o wide.exe
PS> gdb -q .\wide.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7aa351450 in main ()
(gdb) x/i $rip
=> 0x7ff7aa351450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 26 wide
```

#### Step 1 of 20, line 48: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7aa351450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7aa357170     140701689278832        r8  0x7b7200           8090112              * rip    0x7ff7aa351454     <main.main_Short>
  rbx 0x7ff7aa357040     140701689278528        r9  0x7b3708           8075016                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7e6aae24bd68     138996653276520        cs     0x33               51
  rdx 0x7adee0           8052448                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7aa357040
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff7aa351450` and is now `0x7ff7aa351454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 20, line 50: `lea rcx, [Text_Short]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7aa351454 <main.main_Short>:    lea    rcx,[rip+0x1ba5]        # 0x7ff7aa353000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7aa357170     140701689278832        r8  0x7b7200           8090112              * rip    0x7ff7aa35145b     <main.main_Short+7>
  rbx 0x7ff7aa357040     140701689278528        r9  0x7b3708           8075016                eflags 0x206              [ PF IF ]
* rcx 0x7ff7aa353000     140701689262080        r10 0x7e6aae24bd68     138996653276520        cs     0x33               51
  rdx 0x7adee0           8052448                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7aa357040
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7aa353000` goes into `rcx`. This is the address of `Text_Short`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7aa353000`. `rip` was `0x7ff7aa351454` and is now `0x7ff7aa35145b`. The instruction is 7 bytes long (`48 8d 0d a5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 20, line 51: `mov eax, LARGE`

*load the large number*

```text
(gdb) x/i $rip
=> 0x7ff7aa35145b <main.main_Short+7>:    mov    eax,0xb2d05e00
(gdb) stepi
(gdb) info registers
* rax 0xb2d05e00         3000000000             r8  0x7b7200           8090112              * rip    0x7ff7aa351460     <main.main_Short+12>
  rbx 0x7ff7aa357040     140701689278528        r9  0x7b3708           8075016                eflags 0x206              [ PF IF ]
  rcx 0x7ff7aa353000     140701689262080        r10 0x7e6aae24bd68     138996653276520        cs     0x33               51
  rdx 0x7adee0           8052448                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7aa357040
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It puts the number `0xb2d05e00` into `eax`. That fills 4 bytes. Before, `eax` held `0xaa357170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7aa357170` and is now `0xb2d05e00`. `rip` was `0x7ff7aa35145b` and is now `0x7ff7aa351460`. The instruction is 5 bytes long (`b8 00 5e d0 b2`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 20, line 52: `imul eax, eax, 4`

*multiply, the front is lost*

```text
(gdb) x/i $rip
=> 0x7ff7aa351460 <main.main_Short+12>:    imul   eax,eax,0x4
(gdb) stepi
(gdb) info registers
* rax 0xcb417800         3410065408             r8  0x7b7200           8090112              * rip    0x7ff7aa351463     <main.main_Short+15>
  rbx 0x7ff7aa357040     140701689278528        r9  0x7b3708           8075016              * eflags 0xa87              [ CF PF SF IF OF ]
  rcx 0x7ff7aa353000     140701689262080        r10 0x7e6aae24bd68     138996653276520        cs     0x33               51
  rdx 0x7adee0           8052448                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7aa357040
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It multiplies with a sign: 0xb2d05e00 × 4 = -884901888. The result goes into `eax`.
- **Registers:**  `rax` was `0xb2d05e00` and is now `0xcb417800`. `rip` was `0x7ff7aa351460` and is now `0x7ff7aa351463`. The instruction is 3 bytes long (`6b c0 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the result did not fit. The other flags have no meaning after `imul`. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 5 of 20, line 53: `mov edx, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x7ff7aa351463 <main.main_Short+15>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0xcb417800         3410065408             r8  0x7b7200           8090112              * rip    0x7ff7aa351465     <main.main_Short+17>
  rbx 0x7ff7aa357040     140701689278528        r9  0x7b3708           8075016                eflags 0xa87              [ CF PF SF IF OF ]
  rcx 0x7ff7aa353000     140701689262080        r10 0x7e6aae24bd68     138996653276520        cs     0x33               51
* rdx 0xcb417800         3410065408             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7aa357040
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0xcb417800` (with a sign that is -884901888). Before, `edx` held `0x7adee0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7adee0` and is now `0xcb417800`. `rip` was `0x7ff7aa351463` and is now `0x7ff7aa351465`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 6 of 20, line 54: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7aa351465 <main.main_Short+17>:    call   0x7ff7aa352600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa35146a     <main.main_Pair>
  rbx 0x7ff7aa357040     140701689278528      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa76           6290038                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000cb417800
0x5ffe70:    0x00000000007b7200    0x00000000007b3708
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xcb417800` and is now `0x16`. `rcx` was `0x7ff7aa353000` and is now `0x5ffdb0`. `rdx` was `0xcb417800` and is now `0x10000`. `r8` was `0x7b7200` and is now `0x7ffffffffffffffc`. `r9` was `0x7b3708` and is now `0x2042`. `r10` was `0x7e6aae24bd68` and is now `0x5ffa76`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7aa351465` and is now `0x7ff7aa35146a`. The instruction is 5 bytes long (`e8 96 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` **`OF=0`**
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 20, line 56: `mov eax, LARGE`

*load the large number*

```text
(gdb) x/i $rip
=> 0x7ff7aa35146a <main.main_Pair>:    mov    eax,0xb2d05e00
(gdb) stepi
(gdb) info registers
* rax 0xb2d05e00         3000000000             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa35146f     <main.main_Pair+5>
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa76           6290038                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000cb417800
0x5ffe70:    0x00000000007b7200    0x00000000007b3708
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It puts the number `0xb2d05e00` into `eax`. That fills 4 bytes. Before, `eax` held 22 (in hex `0x16`). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x16` and is now `0xb2d05e00`. `rip` was `0x7ff7aa35146a` and is now `0x7ff7aa35146f`. The instruction is 5 bytes long (`b8 00 5e d0 b2`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 20, line 57: `mov ecx, 4`

*load 4*

```text
(gdb) x/i $rip
=> 0x7ff7aa35146f <main.main_Pair+5>:    mov    ecx,0x4
(gdb) stepi
(gdb) info registers
  rax 0xb2d05e00         3000000000             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa351474     <main.main_Pair+10>
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x4                4                      r10 0x5ffa76           6290038                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000cb417800
0x5ffe70:    0x00000000007b7200    0x00000000007b3708
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It puts the number `4` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x4`. `rip` was `0x7ff7aa35146f` and is now `0x7ff7aa351474`. The instruction is 5 bytes long (`b9 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 20, line 58: `mul ecx`

*multiply into edx and eax*

```text
(gdb) x/i $rip
=> 0x7ff7aa351474 <main.main_Pair+10>:    mul    ecx
(gdb) stepi
(gdb) info registers
* rax 0xcb417800         3410065408             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa351476     <main.main_Pair+12>
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                 * eflags 0xa87              [ CF PF SF IF OF ]
  rcx 0x4                4                      r10 0x5ffa76           6290038                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000cb417800
0x5ffe70:    0x00000000007b7200    0x00000000007b3708
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It multiplies `eax` with `ecx`: 0xb2d05e00 × 4. The result can be twice as long, so it gets two registers: the lower part is in `rax` (`0xcb417800`) and the upper part is in `rdx` (`2`).
- **Registers:**  `rax` was `0xb2d05e00` and is now `0xcb417800`. `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff7aa351474` and is now `0x7ff7aa351476`. The instruction is 2 bytes long (`f7 e1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the upper part is needed. The other flags have no meaning now. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 10 of 20, line 59: `mov r8d, eax`

*load the lower half*

```text
(gdb) x/i $rip
=> 0x7ff7aa351476 <main.main_Pair+12>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0xcb417800         3410065408           * r8  0xcb417800         3410065408           * rip    0x7ff7aa351479     <main.main_Pair+15>
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                   eflags 0xa87              [ CF PF SF IF OF ]
  rcx 0x4                4                      r10 0x5ffa76           6290038                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000cb417800
0x5ffe70:    0x00000000007b7200    0x00000000007b3708
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `0xcb417800` (with a sign that is -884901888). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xcb417800`. `rip` was `0x7ff7aa351476` and is now `0x7ff7aa351479`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 11 of 20, line 60: `lea rcx, [Text_Pair]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7aa351479 <main.main_Pair+15>:    lea    rcx,[rip+0x1b8f]        # 0x7ff7aa35300f <Text_Pair>
(gdb) stepi
(gdb) info registers
  rax 0xcb417800         3410065408             r8  0xcb417800         3410065408           * rip    0x7ff7aa351480     <main.main_Pair+22>
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                   eflags 0xa87              [ CF PF SF IF OF ]
* rcx 0x7ff7aa35300f     140701689262095        r10 0x5ffa76           6290038                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000cb417800
0x5ffe70:    0x00000000007b7200    0x00000000007b3708
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7aa35300f` goes into `rcx`. This is the address of `Text_Pair`.
- **Registers:**  `rcx` was `0x4` and is now `0x7ff7aa35300f`. `rip` was `0x7ff7aa351479` and is now `0x7ff7aa351480`. The instruction is 7 bytes long (`48 8d 0d 8f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 12 of 20, line 61: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff7aa351480 <main.main_Pair+22>:    call   0x7ff7aa352600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1d               29                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa351485     <main.main_Long>
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa78           6290040                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x00000000cb417800    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 29 (in hex `0x1d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xcb417800` and is now `0x1d`. `rcx` was `0x7ff7aa35300f` and is now `0x5ffdb0`. `rdx` was `0x2` and is now `0x10000`. `r8` was `0xcb417800` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa76` and is now `0x5ffa78`. `rip` was `0x7ff7aa351480` and is now `0x7ff7aa351485`. The instruction is 5 bytes long (`e8 7b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` **`OF=0`**
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 20, line 63: `lea rcx, [Text_Long]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7aa351485 <main.main_Long>:    lea    rcx,[rip+0x1b99]        # 0x7ff7aa353025 <Text_Long>
(gdb) stepi
(gdb) info registers
  rax 0x1d               29                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa35148c     <main.main_Long+7>
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7aa353025     140701689262117        r10 0x5ffa78           6290040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x00000000cb417800    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7aa353025` goes into `rcx`. This is the address of `Text_Long`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7aa353025`. `rip` was `0x7ff7aa351485` and is now `0x7ff7aa35148c`. The instruction is 7 bytes long (`48 8d 0d 99 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 20, line 64: `mov eax, LARGE`

*load the large number*

```text
(gdb) x/i $rip
=> 0x7ff7aa35148c <main.main_Long+7>:    mov    eax,0xb2d05e00
(gdb) stepi
(gdb) info registers
* rax 0xb2d05e00         3000000000             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa351491     <main.main_Long+12>
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7aa353025     140701689262117        r10 0x5ffa78           6290040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x00000000cb417800    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It puts the number `0xb2d05e00` into `eax`. That fills 4 bytes. Before, `eax` held 29 (in hex `0x1d`). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1d` and is now `0xb2d05e00`. `rip` was `0x7ff7aa35148c` and is now `0x7ff7aa351491`. The instruction is 5 bytes long (`b8 00 5e d0 b2`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 20, line 65: `imul rax, rax, 4`

*multiply with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff7aa351491 <main.main_Long+12>:    imul   rax,rax,0x4
(gdb) stepi
(gdb) info registers
* rax 0x2cb417800        12000000000            r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa351495     <main.main_Long+16>
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7aa353025     140701689262117        r10 0x5ffa78           6290040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x00000000cb417800    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It multiplies with a sign: 0xb2d05e00 × 4 = 0x2cb417800. The result goes into `rax`.
- **Registers:**  `rax` was `0xb2d05e00` and is now `0x2cb417800`. `rip` was `0x7ff7aa351491` and is now `0x7ff7aa351495`. The instruction is 4 bytes long (`48 6b c0 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 20, line 66: `mov rdx, rax`

*load the result*

```text
(gdb) x/i $rip
=> 0x7ff7aa351495 <main.main_Long+16>:    mov    rdx,rax
(gdb) stepi
(gdb) info registers
  rax 0x2cb417800        12000000000            r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa351498     <main.main_Long+19>
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7aa353025     140701689262117        r10 0x5ffa78           6290040                cs     0x33               51
* rdx 0x2cb417800        12000000000            r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x00000000cb417800    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rdx`. The number is `0x2cb417800`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x2cb417800`. `rip` was `0x7ff7aa351495` and is now `0x7ff7aa351498`. The instruction is 3 bytes long (`48 89 c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 20, line 67: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7aa351498 <main.main_Long+19>:    call   0x7ff7aa352600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x17               23                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa35149d     <main.main_Pop_Regi…
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa75           6290037                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000002cb417800
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 23 (in hex `0x17`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2cb417800` and is now `0x17`. `rcx` was `0x7ff7aa353025` and is now `0x5ffdb0`. `rdx` was `0x2cb417800` and is now `0x10000`. `r10` was `0x5ffa78` and is now `0x5ffa75`. `rip` was `0x7ff7aa351498` and is now `0x7ff7aa35149d`. The instruction is 5 bytes long (`e8 63 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 20, line 69: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7aa35149d <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa35149f     <main.main_Pop_Regi…
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa75           6290037                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000002cb417800
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7aa3510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 23 (in hex `0x17`).
- **Registers:**  `rax` was `0x17` and is now `0x0`. `rip` was `0x7ff7aa35149d` and is now `0x7ff7aa35149f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 20, line 70: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7aa35149f <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa3514a3     <main.main_Pop_Regi…
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa75           6290037                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7aa3510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7aa3514b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff7aa35149f` and is now `0x7ff7aa3514a3`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

**This page shows the steps 1 to 19 of the 20 steps of `wide`.** You find all of them in the extra book [20-multiply.pdf](../textbook/steps/20-multiply.pdf).

The other steps follow in [Week 27a](../WEEK027/WEEK027a.md).

---

## More Programs

The extra book [20-multiply.pdf](../textbook/steps/20-multiply.pdf) shows the steps of the other programs of this chapter, too: `broken` (7), `change` (12), `crash` (4), `digits` (11), `fixed` (9), `gaps` (5), `order` (6), `seconds` (4), `tile` (11), `trace` (10).

[Back to Week 26](WEEK026.md)
