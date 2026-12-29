# Week 20a: Every Line and Every Step in GDB

This is the second notebook of [Week 20](WEEK020.md), *Numbers Below Zero: Two's Complement, movsx and movzx*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `twins.asm`: the source code

```nasm
;
; FILE: twins.asm
;
; DESCRIPTION:
; Shows that one row of bits can be two numbers.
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
  db        "%08X  without sign %u  with sign %d", 10, 0        ; line for one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the same bits with and without a sign.
;
; @details The register does not know which one is meant.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Five:
  mov       ebx, 5                                              ; load 5
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the bits
  mov       r8d, ebx                                            ; load them again
  mov       r9d, ebx                                            ; and once more
  call      printf                                              ; show it
.main_Negative:
  neg       ebx                                                 ; turn 5 into -5
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the bits
  mov       r8d, ebx                                            ; load them again
  mov       r9d, ebx                                            ; and once more
  call      printf                                              ; show it
.main_Smallest:
  mov       ebx, 0x80000000                                     ; load only the highest bit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the bits
  mov       r8d, ebx                                            ; load them again
  mov       r9d, ebx                                            ; and once more
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                        | **What it does**                                             |
| -------- | ----------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                                 | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                                         | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "%08X without sign %u with sign %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `main:`                                         | The function `main` begins here. What it does: Shows the same bits with and without a sign. |
| 41       | `.main_Push_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 42       | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 43       | `sub rsp, 32`                                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 44       | `.main_Five:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Five`. |
| 45       | `mov ebx, 5`                                    | It puts the number 5 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 46       | `lea rcx, [Text]`                               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 47       | `mov edx, ebx`                                  | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 48       | `mov r8d, ebx`                                  | It copies the number in `ebx` into `r8d`. `ebx` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 49       | `mov r9d, ebx`                                  | It copies the number in `ebx` into `r9d`. `ebx` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 50       | `call printf`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 51       | `.main_Negative:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Negative`. |
| 52       | `neg ebx`                                       | It turns the sign of `ebx` around: 5 becomes -5, and -5 becomes 5. Writing to `ebx` sets the upper half of `rbx` to 0. CF becomes 1 if the number was not 0, ZF if the result is 0, and SF if it is below 0. |
| 53       | `lea rcx, [Text]`                               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `mov edx, ebx`                                  | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 55       | `mov r8d, ebx`                                  | It copies the number in `ebx` into `r8d`. `ebx` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 56       | `mov r9d, ebx`                                  | It copies the number in `ebx` into `r9d`. `ebx` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 57       | `call printf`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 58       | `.main_Smallest:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Smallest`. |
| 59       | `mov ebx, 0x80000000`                           | It puts the number `0x80000000` (2147483648) into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 60       | `lea rcx, [Text]`                               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `mov edx, ebx`                                  | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 62       | `mov r8d, ebx`                                  | It copies the number in `ebx` into `r8d`. `ebx` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 63       | `mov r9d, ebx`                                  | It copies the number in `ebx` into `r9d`. `ebx` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 64       | `call printf`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 65       | `.main_Pop_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 66       | `xor eax, eax`                                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `add rsp, 32`                                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 68       | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 69       | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `twins` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK020
PS> nasm -f win64 twins.asm
PS> gcc twins.obj -o twins.exe
PS> gdb -q .\twins.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7d7981450 in main ()
(gdb) x/i $rip
=> 0x7ff7d7981450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 20 twins
```

#### Step 1 of 24, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d7981450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7987170     140702450741616        r8  0x7371e0           7565792              * rip    0x7ff7d7981451     <main+1>
  rbx 0x7ff7d7987040     140702450741312        r9  0x7336f8           7550712                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x689392545d9a     114983024483738        cs     0x33               51
  rdx 0x72def0           7528176                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d79814b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7d7987040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7d7981450` and is now `0x7ff7d7981451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 98 d7 f7 7f 00 00`. As a number that is `0x7ff7d7987040`.

#### Step 2 of 24, line 43: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d7981451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7987170     140702450741616        r8  0x7371e0           7565792              * rip    0x7ff7d7981455     <main.main_Five>
  rbx 0x7ff7d7987040     140702450741312        r9  0x7336f8           7550712                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x689392545d9a     114983024483738        cs     0x33               51
  rdx 0x72def0           7528176                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d7987040
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff7d7981451` and is now `0x7ff7d7981455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 24, line 45: `mov ebx, 5`

*load 5*

```text
(gdb) x/i $rip
=> 0x7ff7d7981455 <main.main_Five>:    mov    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7987170     140702450741616        r8  0x7371e0           7565792              * rip    0x7ff7d798145a     <main.main_Five+5>
* rbx 0x5                5                      r9  0x7336f8           7550712                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x689392545d9a     114983024483738        cs     0x33               51
  rdx 0x72def0           7528176                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d7987040
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `5` into `ebx`. That fills 4 bytes. Before, `ebx` held `0xd7987040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff7d7987040` and is now `0x5`. `rip` was `0x7ff7d7981455` and is now `0x7ff7d798145a`. The instruction is 5 bytes long (`bb 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 24, line 46: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d798145a <main.main_Five+5>:    lea    rcx,[rip+0x1b9f]        # 0x7ff7d7983000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7987170     140702450741616        r8  0x7371e0           7565792              * rip    0x7ff7d7981461     <main.main_Five+12>
  rbx 0x5                5                      r9  0x7336f8           7550712                eflags 0x206              [ PF IF ]
* rcx 0x7ff7d7983000     140702450724864        r10 0x689392545d9a     114983024483738        cs     0x33               51
  rdx 0x72def0           7528176                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d7987040
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d7983000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7d7983000`. `rip` was `0x7ff7d798145a` and is now `0x7ff7d7981461`. The instruction is 7 bytes long (`48 8d 0d 9f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 24, line 47: `mov edx, ebx`

*load the bits*

```text
(gdb) x/i $rip
=> 0x7ff7d7981461 <main.main_Five+12>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7987170     140702450741616        r8  0x7371e0           7565792              * rip    0x7ff7d7981463     <main.main_Five+14>
  rbx 0x5                5                      r9  0x7336f8           7550712                eflags 0x206              [ PF IF ]
  rcx 0x7ff7d7983000     140702450724864        r10 0x689392545d9a     114983024483738        cs     0x33               51
* rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d7987040
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `5`. Before, `edx` held `0x72def0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x72def0` and is now `0x5`. `rip` was `0x7ff7d7981461` and is now `0x7ff7d7981463`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 24, line 48: `mov r8d, ebx`

*load them again*

```text
(gdb) x/i $rip
=> 0x7ff7d7981463 <main.main_Five+14>:    mov    r8d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7987170     140702450741616      * r8  0x5                5                    * rip    0x7ff7d7981466     <main.main_Five+17>
  rbx 0x5                5                      r9  0x7336f8           7550712                eflags 0x206              [ PF IF ]
  rcx 0x7ff7d7983000     140702450724864        r10 0x689392545d9a     114983024483738        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d7987040
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r8d`. The number is `5`. Before, `r8d` held `0x7371e0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7371e0` and is now `0x5`. `rip` was `0x7ff7d7981463` and is now `0x7ff7d7981466`. The instruction is 3 bytes long (`41 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 24, line 49: `mov r9d, ebx`

*and once more*

```text
(gdb) x/i $rip
=> 0x7ff7d7981466 <main.main_Five+17>:    mov    r9d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7987170     140702450741616        r8  0x5                5                    * rip    0x7ff7d7981469     <main.main_Five+20>
  rbx 0x5                5                    * r9  0x5                5                      eflags 0x206              [ PF IF ]
  rcx 0x7ff7d7983000     140702450724864        r10 0x689392545d9a     114983024483738        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d7987040
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r9d`. The number is `5`. Before, `r9d` held `0x7336f8`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x7336f8` and is now `0x5`. `rip` was `0x7ff7d7981466` and is now `0x7ff7d7981469`. The instruction is 3 bytes long (`41 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 24, line 50: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d7981469 <main.main_Five+20>:    call   0x7ff7d7982600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x26               38                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d798146e     <main.main_Negative>
  rbx 0x5                5                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000005    0x0000000000000005
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 38 (in hex `0x26`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7d7987170` and is now `0x26`. `rcx` was `0x7ff7d7983000` and is now `0x5ffdb0`. `rdx` was `0x5` and is now `0x10000`. `r8` was `0x5` and is now `0x7ffffffffffffffc`. `r9` was `0x5` and is now `0x2042`. `r10` was `0x689392545d9a` and is now `0x5ffa7f`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7d7981469` and is now `0x7ff7d798146e`. The instruction is 5 bytes long (`e8 92 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 24, line 52: `neg ebx`

*turn 5 into -5*

```text
(gdb) x/i $rip
=> 0x7ff7d798146e <main.main_Negative>:    neg    ebx
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7981470     <main.main_Negative…
* rbx 0xfffffffb         4294967291             r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000005    0x0000000000000005
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It turns the sign around: 0 − 5 = -5.
- **Registers:**  `rbx` was `0x5` and is now `0xfffffffb`. `rip` was `0x7ff7d798146e` and is now `0x7ff7d7981470`. The instruction is 2 bytes long (`f7 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because the number was not 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 24, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d7981470 <main.main_Negative+2>:    lea    rcx,[rip+0x1b89]        # 0x7ff7d7983000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7981477     <main.main_Negative…
  rbx 0xfffffffb         4294967291             r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff7d7983000     140702450724864        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000005    0x0000000000000005
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d7983000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d7983000`. `rip` was `0x7ff7d7981470` and is now `0x7ff7d7981477`. The instruction is 7 bytes long (`48 8d 0d 89 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 24, line 54: `mov edx, ebx`

*load the bits*

```text
(gdb) x/i $rip
=> 0x7ff7d7981477 <main.main_Negative+9>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7981479     <main.main_Negative…
  rbx 0xfffffffb         4294967291             r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7d7983000     140702450724864        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0xfffffffb         4294967291             r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000005    0x0000000000000005
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0xfffffffb` (with a sign that is -5). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xfffffffb`. `rip` was `0x7ff7d7981477` and is now `0x7ff7d7981479`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 24, line 55: `mov r8d, ebx`

*load them again*

```text
(gdb) x/i $rip
=> 0x7ff7d7981479 <main.main_Negative+11>:    mov    r8d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x26               38                   * r8  0xfffffffb         4294967291           * rip    0x7ff7d798147c     <main.main_Negative…
  rbx 0xfffffffb         4294967291             r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7d7983000     140702450724864        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0xfffffffb         4294967291             r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000005    0x0000000000000005
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r8d`. The number is `0xfffffffb` (with a sign that is -5). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xfffffffb`. `rip` was `0x7ff7d7981479` and is now `0x7ff7d798147c`. The instruction is 3 bytes long (`41 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 24, line 56: `mov r9d, ebx`

*and once more*

```text
(gdb) x/i $rip
=> 0x7ff7d798147c <main.main_Negative+14>:    mov    r9d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r8  0xfffffffb         4294967291           * rip    0x7ff7d798147f     <main.main_Negative…
  rbx 0xfffffffb         4294967291           * r9  0xfffffffb         4294967291             eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7d7983000     140702450724864        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0xfffffffb         4294967291             r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000005    0x0000000000000005
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r9d`. The number is `0xfffffffb` (with a sign that is -5). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0xfffffffb`. `rip` was `0x7ff7d798147c` and is now `0x7ff7d798147f`. The instruction is 3 bytes long (`41 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 24, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d798147f <main.main_Negative+17>:    call   0x7ff7d7982600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x30               48                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7981484     <main.main_Smallest>
  rbx 0xfffffffb         4294967291           * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000fffffffb
0x5ffe70:    0x00000000fffffffb    0x00000000fffffffb
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 48 (in hex `0x30`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x26` and is now `0x30`. `rcx` was `0x7ff7d7983000` and is now `0x5ffdb0`. `rdx` was `0xfffffffb` and is now `0x10000`. `r8` was `0xfffffffb` and is now `0x7ffffffffffffffc`. `r9` was `0xfffffffb` and is now `0x2042`. `rip` was `0x7ff7d798147f` and is now `0x7ff7d7981484`. The instruction is 5 bytes long (`e8 7c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 24, line 59: `mov ebx, 0x80000000`

*load only the highest bit*

```text
(gdb) x/i $rip
=> 0x7ff7d7981484 <main.main_Smallest>:    mov    ebx,0x80000000
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7981489     <main.main_Smallest…
* rbx 0x80000000         2147483648             r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000fffffffb
0x5ffe70:    0x00000000fffffffb    0x00000000fffffffb
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0x80000000` into `ebx`. That fills 4 bytes. Before, `ebx` held `0xfffffffb` (with a sign that is -5). That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0xfffffffb` and is now `0x80000000`. `rip` was `0x7ff7d7981484` and is now `0x7ff7d7981489`. The instruction is 5 bytes long (`bb 00 00 00 80`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 24, line 60: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d7981489 <main.main_Smallest+5>:    lea    rcx,[rip+0x1b70]        # 0x7ff7d7983000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7981490     <main.main_Smallest…
  rbx 0x80000000         2147483648             r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7d7983000     140702450724864        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000fffffffb
0x5ffe70:    0x00000000fffffffb    0x00000000fffffffb
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d7983000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d7983000`. `rip` was `0x7ff7d7981489` and is now `0x7ff7d7981490`. The instruction is 7 bytes long (`48 8d 0d 70 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 24, line 61: `mov edx, ebx`

*load the bits*

```text
(gdb) x/i $rip
=> 0x7ff7d7981490 <main.main_Smallest+12>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7981492     <main.main_Smallest…
  rbx 0x80000000         2147483648             r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7d7983000     140702450724864        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x80000000         2147483648             r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000fffffffb
0x5ffe70:    0x00000000fffffffb    0x00000000fffffffb
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0x80000000`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x80000000`. `rip` was `0x7ff7d7981490` and is now `0x7ff7d7981492`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 24, line 62: `mov r8d, ebx`

*load them again*

```text
(gdb) x/i $rip
=> 0x7ff7d7981492 <main.main_Smallest+14>:    mov    r8d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                   * r8  0x80000000         2147483648           * rip    0x7ff7d7981495     <main.main_Smallest…
  rbx 0x80000000         2147483648             r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7d7983000     140702450724864        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x80000000         2147483648             r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000fffffffb
0x5ffe70:    0x00000000fffffffb    0x00000000fffffffb
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r8d`. The number is `0x80000000`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x80000000`. `rip` was `0x7ff7d7981492` and is now `0x7ff7d7981495`. The instruction is 3 bytes long (`41 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 24, line 63: `mov r9d, ebx`

*and once more*

```text
(gdb) x/i $rip
=> 0x7ff7d7981495 <main.main_Smallest+17>:    mov    r9d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x80000000         2147483648           * rip    0x7ff7d7981498     <main.main_Smallest…
  rbx 0x80000000         2147483648           * r9  0x80000000         2147483648             eflags 0x202              [ IF ]
  rcx 0x7ff7d7983000     140702450724864        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x80000000         2147483648             r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000fffffffb
0x5ffe70:    0x00000000fffffffb    0x00000000fffffffb
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r9d`. The number is `0x80000000`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x80000000`. `rip` was `0x7ff7d7981495` and is now `0x7ff7d7981498`. The instruction is 3 bytes long (`41 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 24, line 64: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d7981498 <main.main_Smallest+20>:    call   0x7ff7d7982600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x39               57                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d798149d     <main.main_Pop_Regi…
  rbx 0x80000000         2147483648           * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa76           6290038                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000080000000
0x5ffe70:    0x0000000080000000    0x0000000080000000
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 57 (in hex `0x39`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x30` and is now `0x39`. `rcx` was `0x7ff7d7983000` and is now `0x5ffdb0`. `rdx` was `0x80000000` and is now `0x10000`. `r8` was `0x80000000` and is now `0x7ffffffffffffffc`. `r9` was `0x80000000` and is now `0x2042`. `r10` was `0x5ffa7f` and is now `0x5ffa76`. `rip` was `0x7ff7d7981498` and is now `0x7ff7d798149d`. The instruction is 5 bytes long (`e8 63 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 24, line 66: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7d798149d <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d798149f     <main.main_Pop_Regi…
  rbx 0x80000000         2147483648             r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa76           6290038                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000080000000
0x5ffe70:    0x0000000080000000    0x0000000080000000
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 57 (in hex `0x39`).
- **Registers:**  `rax` was `0x39` and is now `0x0`. `rip` was `0x7ff7d798149d` and is now `0x7ff7d798149f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 24, line 67: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d798149f <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d79814a3     <main.main_Pop_Regi…
  rbx 0x80000000         2147483648             r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa76           6290038                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d7987040    0x00007ff7d79810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d79814b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff7d798149f` and is now `0x7ff7d79814a3`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 24, line 68: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d79814a3 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d79814a4     <main.main_Pop_Regi…
* rbx 0x7ff7d7987040     140702450741312        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa76           6290038                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7d79810c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d79814b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7d7987040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x80000000` and is now `0x7ff7d7987040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7d79814a3` and is now `0x7ff7d79814a4`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 98 d7 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 24, line 69: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7d79814a4 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d79810c9     <__tmainCRTStartup+…
  rbx 0x7ff7d7987040     140702450741312        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa76           6290038                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d7987048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d79814b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/37xb 0x7ff7d7983000
0x7ff7d7983000 <__data_start__>:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x7ff7d7983008 <__data_start__+8>:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x7ff7d7983010 <__data_start__+16>:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x7ff7d7983018 <__data_start__+24>:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x7ff7d7983020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d79810c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7d79814a4` and is now `0x7ff7d79810c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 98 d7 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `widen.asm`: the source code

```nasm
;
; FILE: widen.asm
;
; DESCRIPTION:
; Moves a small number into a large register in two ways.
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
Small:
  db        -5                                                  ; one byte with the bits FB
Text_Zero:
  db        "movzx  %08X  %d", 10, 0                            ; line for zeros
Text_Sign:
  db        "movsx  %08X  %d", 10, 0                            ; line for the sign

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fills the upper bits with zeros, and then with the sign.
;
; @details Only movsx keeps the value of a number below zero.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Zero:
  lea       rcx, [Text_Zero]                                    ; load address of the line
  movzx     edx, byte [Small]                                   ; fill up with zeros
  mov       r8d, edx                                            ; copy it
  call      printf                                              ; show it
.main_Sign:
  lea       rcx, [Text_Sign]                                    ; load address of the line
  movsx     edx, byte [Small]                                   ; fill up with the sign
  mov       r8d, edx                                            ; copy it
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
| 23       | `Small:`                    | A name for the memory that follows. In the code, `Small` is the address of its first byte, and `[Small]` is what lies there. |
| 24       | `db -5`                     | It writes a number into memory. `db` means 1 byte for each number. |
| 25       | `Text_Zero:`                | A name for the memory that follows. In the code, `Text_Zero` is the address of its first byte, and `[Text_Zero]` is what lies there. |
| 26       | `db "movzx %08X %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Sign:`                | A name for the memory that follows. In the code, `Text_Sign` is the address of its first byte, and `[Text_Sign]` is what lies there. |
| 28       | `db "movsx %08X %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                     | The function `main` begins here. What it does: Fills the upper bits with zeros, and then with the sign. |
| 45       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `sub rsp, 40`               | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `.main_Zero:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Zero`. |
| 48       | `lea rcx, [Text_Zero]`      | It works out the address of `Text_Zero` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 49       | `movzx edx, byte [Small]`   | It copies the number in memory at the place that is called `Small` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 50       | `mov r8d, edx`              | It copies the number in `edx` into `r8d`. `edx` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 51       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 52       | `.main_Sign:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Sign`. |
| 53       | `lea rcx, [Text_Sign]`      | It works out the address of `Text_Sign` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `movsx edx, byte [Small]`   | It copies the number in memory at the place that is called `Small` (1 byte) into the larger register `edx`. The new upper bits become copies of the sign bit, so a number below zero stays the same number. No flag changes. |
| 55       | `mov r8d, edx`              | It copies the number in `edx` into `r8d`. `edx` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 56       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 57       | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 58       | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 59       | `add rsp, 40`               | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 60       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `widen` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK020
PS> nasm -f win64 widen.asm
PS> gcc widen.obj -o widen.exe
PS> gdb -q .\widen.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff69ad91450 in main ()
(gdb) x/i $rip
=> 0x7ff69ad91450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 20 widen
```

#### Step 1 of 12, line 46: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff69ad91450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff69ad97170     140697136623984        r8  0x7771e0           7827936              * rip    0x7ff69ad91454     <main.main_Zero>
  rbx 0x7ff69ad97040     140697136623680        r9  0x7736f8           7812856                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xa2690e34e741     178572093613889        cs     0x33               51
  rdx 0x76def0           7790320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x76def0           7790320                es     0x2b               43
  rbp 0x7ff69ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x76de70           7790192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff69ad97040
0x5ffe80:    0x0000000000000001    0x00007ff69ad910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/35xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x7ff69ad93008 <Text_Zero+7>:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x7ff69ad93010 <Text_Zero+15>:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x7ff69ad93018 <Text_Sign+6>:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x7ff69ad93020 <Text_Sign+14>:    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff69ad91450` and is now `0x7ff69ad91454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 12, line 48: `lea rcx, [Text_Zero]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff69ad91454 <main.main_Zero>:    lea    rcx,[rip+0x1ba6]        # 0x7ff69ad93001 <Text_Zero>
(gdb) stepi
(gdb) info registers
  rax 0x7ff69ad97170     140697136623984        r8  0x7771e0           7827936              * rip    0x7ff69ad9145b     <main.main_Zero+7>
  rbx 0x7ff69ad97040     140697136623680        r9  0x7736f8           7812856                eflags 0x206              [ PF IF ]
* rcx 0x7ff69ad93001     140697136607233        r10 0xa2690e34e741     178572093613889        cs     0x33               51
  rdx 0x76def0           7790320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x76def0           7790320                es     0x2b               43
  rbp 0x7ff69ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x76de70           7790192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff69ad97040
0x5ffe80:    0x0000000000000001    0x00007ff69ad910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/35xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x7ff69ad93008 <Text_Zero+7>:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x7ff69ad93010 <Text_Zero+15>:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x7ff69ad93018 <Text_Sign+6>:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x7ff69ad93020 <Text_Sign+14>:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff69ad93001` goes into `rcx`. This is the address of `Text_Zero`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff69ad93001`. `rip` was `0x7ff69ad91454` and is now `0x7ff69ad9145b`. The instruction is 7 bytes long (`48 8d 0d a6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 12, line 49: `movzx edx, byte [Small]`

*fill up with zeros*

```text
(gdb) x/i $rip
=> 0x7ff69ad9145b <main.main_Zero+7>:    movzx  edx,BYTE PTR [rip+0x1b9e]        # 0x7ff69ad93000 <__data_start__>
(gdb) x/1xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb
(gdb) stepi
(gdb) info registers
  rax 0x7ff69ad97170     140697136623984        r8  0x7771e0           7827936              * rip    0x7ff69ad91462     <main.main_Zero+14>
  rbx 0x7ff69ad97040     140697136623680        r9  0x7736f8           7812856                eflags 0x206              [ PF IF ]
  rcx 0x7ff69ad93001     140697136607233        r10 0xa2690e34e741     178572093613889        cs     0x33               51
* rdx 0xfb               251                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x76def0           7790320                es     0x2b               43
  rbp 0x7ff69ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x76de70           7790192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff69ad97040
0x5ffe80:    0x0000000000000001    0x00007ff69ad910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb
(gdb) x/35xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x7ff69ad93008 <Text_Zero+7>:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x7ff69ad93010 <Text_Zero+15>:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x7ff69ad93018 <Text_Sign+6>:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x7ff69ad93020 <Text_Sign+14>:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff69ad93000`. That is the place that we call `Small`. It takes the small number `0xfb` (with a sign that is -5) from the memory at `[Small]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 251 (in hex `0xfb`).
- **Registers:**  `rdx` was `0x76def0` and is now `0xfb`. `rip` was `0x7ff69ad9145b` and is now `0x7ff69ad91462`. The instruction is 7 bytes long (`0f b6 15 9e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff69ad93000` (`Small`): `fb`. The lowest byte stands first. Reading does not change them.

#### Step 4 of 12, line 50: `mov r8d, edx`

*copy it*

```text
(gdb) x/i $rip
=> 0x7ff69ad91462 <main.main_Zero+14>:    mov    r8d,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff69ad97170     140697136623984      * r8  0xfb               251                  * rip    0x7ff69ad91465     <main.main_Zero+17>
  rbx 0x7ff69ad97040     140697136623680        r9  0x7736f8           7812856                eflags 0x206              [ PF IF ]
  rcx 0x7ff69ad93001     140697136607233        r10 0xa2690e34e741     178572093613889        cs     0x33               51
  rdx 0xfb               251                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x76def0           7790320                es     0x2b               43
  rbp 0x7ff69ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x76de70           7790192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff69ad97040
0x5ffe80:    0x0000000000000001    0x00007ff69ad910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/35xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x7ff69ad93008 <Text_Zero+7>:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x7ff69ad93010 <Text_Zero+15>:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x7ff69ad93018 <Text_Sign+6>:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x7ff69ad93020 <Text_Sign+14>:    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r8d`. The number is 251 (in hex `0xfb`). Before, `r8d` held `0x7771e0`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7771e0` and is now `0xfb`. `rip` was `0x7ff69ad91462` and is now `0x7ff69ad91465`. The instruction is 3 bytes long (`41 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 12, line 51: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff69ad91465 <main.main_Zero+17>:    call   0x7ff69ad925e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x15               21                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff69ad9146a     <main.main_Sign>
  rbx 0x7ff69ad97040     140697136623680      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x76def0           7790320                es     0x2b               43
  rbp 0x7ff69ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x76de70           7790192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000fb
0x5ffe70:    0x00000000000000fb    0x00000000007736f8
0x5ffe80:    0x0000000000000001    0x00007ff69ad910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/35xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x7ff69ad93008 <Text_Zero+7>:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x7ff69ad93010 <Text_Zero+15>:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x7ff69ad93018 <Text_Sign+6>:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x7ff69ad93020 <Text_Sign+14>:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 21 (in hex `0x15`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff69ad97170` and is now `0x15`. `rcx` was `0x7ff69ad93001` and is now `0x5ffdb0`. `rdx` was `0xfb` and is now `0x10000`. `r8` was `0xfb` and is now `0x7ffffffffffffffc`. `r9` was `0x7736f8` and is now `0x2042`. `r10` was `0xa2690e34e741` and is now `0x5ffa7d`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff69ad91465` and is now `0x7ff69ad9146a`. The instruction is 5 bytes long (`e8 76 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 12, line 53: `lea rcx, [Text_Sign]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff69ad9146a <main.main_Sign>:    lea    rcx,[rip+0x1ba1]        # 0x7ff69ad93012 <Text_Sign>
(gdb) stepi
(gdb) info registers
  rax 0x15               21                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff69ad91471     <main.main_Sign+7>
  rbx 0x7ff69ad97040     140697136623680        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff69ad93012     140697136607250        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x76def0           7790320                es     0x2b               43
  rbp 0x7ff69ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x76de70           7790192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000fb
0x5ffe70:    0x00000000000000fb    0x00000000007736f8
0x5ffe80:    0x0000000000000001    0x00007ff69ad910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/35xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x7ff69ad93008 <Text_Zero+7>:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x7ff69ad93010 <Text_Zero+15>:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x7ff69ad93018 <Text_Sign+6>:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x7ff69ad93020 <Text_Sign+14>:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff69ad93012` goes into `rcx`. This is the address of `Text_Sign`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff69ad93012`. `rip` was `0x7ff69ad9146a` and is now `0x7ff69ad91471`. The instruction is 7 bytes long (`48 8d 0d a1 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 12, line 54: `movsx edx, byte [Small]`

*fill up with the sign*

```text
(gdb) x/i $rip
=> 0x7ff69ad91471 <main.main_Sign+7>:    movsx  edx,BYTE PTR [rip+0x1b88]        # 0x7ff69ad93000 <__data_start__>
(gdb) x/1xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb
(gdb) stepi
(gdb) info registers
  rax 0x15               21                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff69ad91478     <main.main_Sign+14>
  rbx 0x7ff69ad97040     140697136623680        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff69ad93012     140697136607250        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0xfffffffb         4294967291             r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x76def0           7790320                es     0x2b               43
  rbp 0x7ff69ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x76de70           7790192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000fb
0x5ffe70:    0x00000000000000fb    0x00000000007736f8
0x5ffe80:    0x0000000000000001    0x00007ff69ad910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb
(gdb) x/35xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x7ff69ad93008 <Text_Zero+7>:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x7ff69ad93010 <Text_Zero+15>:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x7ff69ad93018 <Text_Sign+6>:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x7ff69ad93020 <Text_Sign+14>:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff69ad93000`. That is the place that we call `Small`. It takes the small number `0xfb` (with a sign that is -5) from the memory at `[Small]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with copies of the sign bit, which is 1. So the value with its sign stays the same: -5. The result is `0xfffffffb` (with a sign that is -5).
- **Registers:**  `rdx` was `0x10000` and is now `0xfffffffb`. `rip` was `0x7ff69ad91471` and is now `0x7ff69ad91478`. The instruction is 7 bytes long (`0f be 15 88 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff69ad93000` (`Small`): `fb`. The lowest byte stands first. Reading does not change them.

#### Step 8 of 12, line 55: `mov r8d, edx`

*copy it*

```text
(gdb) x/i $rip
=> 0x7ff69ad91478 <main.main_Sign+14>:    mov    r8d,edx
(gdb) stepi
(gdb) info registers
  rax 0x15               21                   * r8  0xfffffffb         4294967291           * rip    0x7ff69ad9147b     <main.main_Sign+17>
  rbx 0x7ff69ad97040     140697136623680        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff69ad93012     140697136607250        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0xfffffffb         4294967291             r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x76def0           7790320                es     0x2b               43
  rbp 0x7ff69ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x76de70           7790192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000fb
0x5ffe70:    0x00000000000000fb    0x00000000007736f8
0x5ffe80:    0x0000000000000001    0x00007ff69ad910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/35xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x7ff69ad93008 <Text_Zero+7>:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x7ff69ad93010 <Text_Zero+15>:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x7ff69ad93018 <Text_Sign+6>:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x7ff69ad93020 <Text_Sign+14>:    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r8d`. The number is `0xfffffffb` (with a sign that is -5). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xfffffffb`. `rip` was `0x7ff69ad91478` and is now `0x7ff69ad9147b`. The instruction is 3 bytes long (`41 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 12, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff69ad9147b <main.main_Sign+17>:    call   0x7ff69ad925e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff69ad91480     <main.main_Pop_Regi…
  rbx 0x7ff69ad97040     140697136623680        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x76def0           7790320                es     0x2b               43
  rbp 0x7ff69ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x76de70           7790192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000fffffffb
0x5ffe70:    0x00000000fffffffb    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff69ad910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/35xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x7ff69ad93008 <Text_Zero+7>:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x7ff69ad93010 <Text_Zero+15>:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x7ff69ad93018 <Text_Sign+6>:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x7ff69ad93020 <Text_Sign+14>:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x15` and is now `0x14`. `rcx` was `0x7ff69ad93012` and is now `0x5ffdb0`. `rdx` was `0xfffffffb` and is now `0x10000`. `r8` was `0xfffffffb` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa7d` and is now `0x5ffa7f`. `rip` was `0x7ff69ad9147b` and is now `0x7ff69ad91480`. The instruction is 5 bytes long (`e8 60 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 12, line 58: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff69ad91480 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff69ad91482     <main.main_Pop_Regi…
  rbx 0x7ff69ad97040     140697136623680        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x76def0           7790320                es     0x2b               43
  rbp 0x7ff69ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x76de70           7790192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000fffffffb
0x5ffe70:    0x00000000fffffffb    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff69ad910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/35xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x7ff69ad93008 <Text_Zero+7>:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x7ff69ad93010 <Text_Zero+15>:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x7ff69ad93018 <Text_Sign+6>:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x7ff69ad93020 <Text_Sign+14>:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x7ff69ad91480` and is now `0x7ff69ad91482`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 12, line 59: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff69ad91482 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff69ad91486     <main.main_Pop_Regi…
  rbx 0x7ff69ad97040     140697136623680        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x76def0           7790320                es     0x2b               43
  rbp 0x7ff69ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x76de70           7790192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff69ad910c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff69ad91490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/35xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x7ff69ad93008 <Text_Zero+7>:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x7ff69ad93010 <Text_Zero+15>:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x7ff69ad93018 <Text_Sign+6>:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x7ff69ad93020 <Text_Sign+14>:    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff69ad91482` and is now `0x7ff69ad91486`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 12 of 12, line 60: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff69ad91486 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff69ad910c9     <__tmainCRTStartup+…
  rbx 0x7ff69ad97040     140697136623680        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x76def0           7790320                es     0x2b               43
  rbp 0x7ff69ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x76de70           7790192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff69ad91490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/35xb 0x7ff69ad93000
0x7ff69ad93000 <__data_start__>:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x7ff69ad93008 <Text_Zero+7>:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x7ff69ad93010 <Text_Zero+15>:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x7ff69ad93018 <Text_Sign+6>:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x7ff69ad93020 <Text_Sign+14>:    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff69ad910c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff69ad91486` and is now `0x7ff69ad910c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 d9 9a f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [16-negative.pdf](../textbook/steps/16-negative.pdf) shows the steps of the other programs of this chapter, too: `bounce` (9), `broken` (5), `fixed` (5), `gaps` (4), `trace` (7), `warm` (5).

[Back to Week 20](WEEK020.md)
