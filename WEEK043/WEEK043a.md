# Week 43a: Every Line and Every Step in GDB

This is the second notebook of [Week 43](WEEK043.md), *Project: Guess the Number, Your First Complete Game*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `compare.asm`: the source code

```nasm
;
; FILE: compare.asm
;
; DESCRIPTION:
; Step 1 of the project: one single guess.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input

global main                                                     ; let the linker see main

SECRET                        equ 70                            ; the number to find

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "Your guess: ", 0                                   ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Low:
  db        "Too low.", 10, 0                                   ; line for a small number
Text_High:
  db        "Too high.", 10, 0                                  ; line for a large number
Text_Right:
  db        "Right!", 10, 0                                     ; line for the secret number

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Guess:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares one guess with the secret number.
;
; @details There are three answers.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Format]                                       ; load address of the format
  lea       rdx, [Guess]                                        ; load address of the guess
  call      scanf                                               ; wait for the guess
.main_Compare:
  lea       rcx, [Text_Low]                                     ; expect that it is too low
  cmp       dword [Guess], SECRET                               ; compare both numbers
  jl        .main_Show                                          ; branch if it is less
  lea       rcx, [Text_High]                                    ; expect that it is too high
  jg        .main_Show                                          ; branch if it is greater
  lea       rcx, [Text_Right]                                   ; it must be right
.main_Show:
  call      printf                                              ; show the chosen line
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
| 15       | `extern scanf`              | `scanf` is not in this file. The linker finds it in a library. |
| 17       | `global main`               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `SECRET equ 70`             | It gives a number a name: `SECRET` means `70` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Text_Ask:`                 | A name for the memory that follows. In the code, `Text_Ask` is the address of its first byte, and `[Text_Ask]` is what lies there. |
| 27       | `db "Your guess: ", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 28       | `Format:`                   | A name for the memory that follows. In the code, `Format` is the address of its first byte, and `[Format]` is what lies there. |
| 29       | `db "%d", 0`                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 30       | `Text_Low:`                 | A name for the memory that follows. In the code, `Text_Low` is the address of its first byte, and `[Text_Low]` is what lies there. |
| 31       | `db "Too low.", 10, 0`      | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `Text_High:`                | A name for the memory that follows. In the code, `Text_High` is the address of its first byte, and `[Text_High]` is what lies there. |
| 33       | `db "Too high.", 10, 0`     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `Text_Right:`               | A name for the memory that follows. In the code, `Text_Right` is the address of its first byte, and `[Text_Right]` is what lies there. |
| 35       | `db "Right!", 10, 0`        | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 41       | `section .bss`              | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 42       | `Guess:`                    | A name for the memory that follows. In the code, `Guess` is the address of its first byte, and `[Guess]` is what lies there. |
| 43       | `resd 1`                    | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 49       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `main:`                     | The function `main` begins here. What it does: Compares one guess with the secret number. |
| 60       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 61       | `sub rsp, 40`               | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 62       | `.main_Ask:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Ask`. |
| 63       | `lea rcx, [Text_Ask]`       | It works out the address of `Text_Ask` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 65       | `lea rcx, [Format]`         | It works out the address of `Format` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `lea rdx, [Guess]`          | It works out the address of `Guess` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `call scanf`                | It calls the function `scanf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `scanf`. When `scanf` is done, its `ret` comes back to the next line. What `scanf` does: reads and understands input. |
| 68       | `.main_Compare:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Compare`. |
| 69       | `lea rcx, [Text_Low]`       | It works out the address of `Text_Low` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `cmp dword [Guess], SECRET` | It compares the number in memory at the place that is called `Guess` (4 bytes) with the number `SECRET` (that is 70). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 71       | `jl .main_Show`             | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Show`. If no, it simply goes on with the next line. |
| 72       | `lea rcx, [Text_High]`      | It works out the address of `Text_High` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `jg .main_Show`             | It asks: was the first number greater, with a sign? The flags know it: yes means ZF is 0, and SF and OF are the same. If yes, the program goes on at `.main_Show`. If no, it simply goes on with the next line. |
| 74       | `lea rcx, [Text_Right]`     | It works out the address of `Text_Right` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 75       | `.main_Show:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 76       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 77       | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 78       | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 79       | `add rsp, 40`               | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 80       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `compare` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK043
PS> nasm -f win64 compare.asm
PS> gcc compare.obj -o compare.exe
PS> gdb -q .\compare.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run < compare.in
Breakpoint 1, 0x00007ff7c29c1450 in main ()
(gdb) x/i $rip
=> 0x7ff7c29c1450 <main>:    sub    rsp,0x28
```

This program waits for the keyboard. For the book we typed this, one after the other: `50`. It stands in the file `compare.in` next to the program. The sign `<` gives this file to the program instead of the keyboard, so that you see the same steps as in the book. `gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 43 compare
```

#### Step 1 of 18, line 61: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c29c1450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c29c7190     140702098682256        r8  0x6abc70           6995056              * rip    0x7ff7c29c1454     <main.main_Ask>
  rbx 0x7ff7c29c7050     140702098681936        r9  0x6ad008           7000072                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x375300891e6a     60829630799466         cs     0x33               51
  rdx 0x6abbd0           6994896                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7c29c7050
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff7c29c1450` and is now `0x7ff7c29c1454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 18, line 63: `lea rcx, [Text_Ask]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7c29c1454 <main.main_Ask>:    lea    rcx,[rip+0x1ba5]        # 0x7ff7c29c3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c29c7190     140702098682256        r8  0x6abc70           6995056              * rip    0x7ff7c29c145b     <main.main_Ask+7>
  rbx 0x7ff7c29c7050     140702098681936        r9  0x6ad008           7000072                eflags 0x206              [ PF IF ]
* rcx 0x7ff7c29c3000     140702098665472        r10 0x375300891e6a     60829630799466         cs     0x33               51
  rdx 0x6abbd0           6994896                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7c29c7050
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c29c3000` goes into `rcx`. This is the address of `Text_Ask`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7c29c3000`. `rip` was `0x7ff7c29c1454` and is now `0x7ff7c29c145b`. The instruction is 7 bytes long (`48 8d 0d a5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 18, line 64: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7c29c145b <main.main_Ask+7>:    call   0x7ff7c29c2630 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c1460     <main.main_Ask+12>
  rbx 0x7ff7c29c7050     140702098681936      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000006abbd0
0x5ffe70:    0x00000000006abc70    0x00000000006ad008
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 12 (in hex `0xc`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7c29c7190` and is now `0xc`. `rcx` was `0x7ff7c29c3000` and is now `0x5ffdb0`. `rdx` was `0x6abbd0` and is now `0x10000`. `r8` was `0x6abc70` and is now `0x7ffffffffffffffc`. `r9` was `0x6ad008` and is now `0x2042`. `r10` was `0x375300891e6a` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7c29c145b` and is now `0x7ff7c29c1460`. The instruction is 5 bytes long (`e8 d0 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 18, line 65: `lea rcx, [Format]`

*load address of the format*

```text
(gdb) x/i $rip
=> 0x7ff7c29c1460 <main.main_Ask+12>:    lea    rcx,[rip+0x1ba6]        # 0x7ff7c29c300d <Format>
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c1467     <main.main_Ask+19>
  rbx 0x7ff7c29c7050     140702098681936        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7c29c300d     140702098665485        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000006abbd0
0x5ffe70:    0x00000000006abc70    0x00000000006ad008
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c29c300d` goes into `rcx`. This is the address of `Format`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7c29c300d`. `rip` was `0x7ff7c29c1460` and is now `0x7ff7c29c1467`. The instruction is 7 bytes long (`48 8d 0d a6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 18, line 66: `lea rdx, [Guess]`

*load address of the guess*

```text
(gdb) x/i $rip
=> 0x7ff7c29c1467 <main.main_Ask+19>:    lea    rdx,[rip+0x5bc2]        # 0x7ff7c29c7030 <Guess>
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c146e     <main.main_Ask+26>
  rbx 0x7ff7c29c7050     140702098681936        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7c29c300d     140702098665485        r10 0x1                1                      cs     0x33               51
* rdx 0x7ff7c29c7030     140702098681904        r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000006abbd0
0x5ffe70:    0x00000000006abc70    0x00000000006ad008
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c29c7030` goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7c29c7030`. `rip` was `0x7ff7c29c1467` and is now `0x7ff7c29c146e`. The instruction is 7 bytes long (`48 8d 15 c2 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 18, line 67: `call scanf`

*wait for the guess*

```text
(gdb) x/i $rip
=> 0x7ff7c29c146e <main.main_Ask+26>:    call   0x7ff7c29c25e0 <scanf>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c1473     <main.main_Compare>
  rbx 0x7ff7c29c7050     140702098681936      * r9  0x7ff7c29c7030     140702098681904        eflags 0x202              [ IF ]
* rcx 0x0                0                    * r10 0x32               50                     cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7c29c7030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It calls a function that we did not write: `scanf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x1`. `rcx` was `0x7ff7c29c300d` and is now `0x0`. `rdx` was `0x7ff7c29c7030` and is now `0x10000`. `r9` was `0x2042` and is now `0x7ff7c29c7030`. `r10` was `0x1` and is now `0x32`. `r11` was `0x5ffcb0` and is now `0x5ffd50`. `rip` was `0x7ff7c29c146e` and is now `0x7ff7c29c1473`. The instruction is 5 bytes long (`e8 6d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 18, line 69: `lea rcx, [Text_Low]`

*expect that it is too low*

```text
(gdb) x/i $rip
=> 0x7ff7c29c1473 <main.main_Compare>:    lea    rcx,[rip+0x1b96]        # 0x7ff7c29c3010 <Text_Low>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c147a     <main.main_Compare+…
  rbx 0x7ff7c29c7050     140702098681936        r9  0x7ff7c29c7030     140702098681904        eflags 0x202              [ IF ]
* rcx 0x7ff7c29c3010     140702098665488        r10 0x32               50                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7c29c7030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c29c3010` goes into `rcx`. This is the address of `Text_Low`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff7c29c3010`. `rip` was `0x7ff7c29c1473` and is now `0x7ff7c29c147a`. The instruction is 7 bytes long (`48 8d 0d 96 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 18, line 70: `cmp dword [Guess], SECRET`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x7ff7c29c147a <main.main_Compare+7>:    cmp    DWORD PTR [rip+0x5baf],0x46        # 0x7ff7c29c7030 <Guess>
(gdb) x/4xb 0x7ff7c29c7030
0x7ff7c29c7030 <Guess>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c1481     <main.main_Compare+…
  rbx 0x7ff7c29c7050     140702098681936        r9  0x7ff7c29c7030     140702098681904      * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7c29c3010     140702098665488        r10 0x32               50                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7c29c7030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7c29c7030
0x7ff7c29c7030 <Guess>:    0x32    0x00    0x00    0x00
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7c29c7030`. `cmp` compares the memory at `[Guess]`, which holds 50 (in hex `0x32`), with the number 70 (in hex `0x46`). Secretly it subtracts: 50 − 70 = -20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c29c147a` and is now `0x7ff7c29c1481`. The instruction is 7 bytes long (`83 3d af 5b 00 00 46`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c29c7030`: `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 9 of 18, line 71: `jl .main_Show`

*branch if it is less*

```text
(gdb) x/i $rip
=> 0x7ff7c29c1481 <main.main_Compare+14>:    jl     0x7ff7c29c1493 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c1493     <main.main_Show>
  rbx 0x7ff7c29c7050     140702098681936        r9  0x7ff7c29c7030     140702098681904        eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7c29c3010     140702098665488        r10 0x32               50                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7c29c7030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Show`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7c29c1481` and is now `0x7ff7c29c1493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 18, line 76: `call printf`

*show the chosen line*

```text
(gdb) x/i $rip
=> 0x7ff7c29c1493 <main.main_Show>:    call   0x7ff7c29c2630 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c1498     <main.main_Pop_Regi…
  rbx 0x7ff7c29c7050     140702098681936      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x6a9878           6985848                cs     0x33               51
  rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000010000
0x5ffe70:    0x7ffffffffffffffc    0x00007ff7c29c7030
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x9`. `rcx` was `0x7ff7c29c3010` and is now `0x5ffdb0`. `r9` was `0x7ff7c29c7030` and is now `0x2042`. `r10` was `0x32` and is now `0x6a9878`. `r11` was `0x5ffd50` and is now `0x5ffcb0`. `rip` was `0x7ff7c29c1493` and is now `0x7ff7c29c1498`. The instruction is 5 bytes long (`e8 98 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 18, line 78: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7c29c1498 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c149a     <main.main_Pop_Regi…
  rbx 0x7ff7c29c7050     140702098681936        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x6a9878           6985848                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000010000
0x5ffe70:    0x7ffffffffffffffc    0x00007ff7c29c7030
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `9`.
- **Registers:**  `rax` was `0x9` and is now `0x0`. `rip` was `0x7ff7c29c1498` and is now `0x7ff7c29c149a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 18, line 79: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c29c149a <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c149e     <main.main_Pop_Regi…
  rbx 0x7ff7c29c7050     140702098681936        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x6a9878           6985848                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7c29c10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7c29c14a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff7c29c149a` and is now `0x7ff7c29c149e`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 13 of 18, line 80: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7c29c149e <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c10c9     <__tmainCRTStartup+…
  rbx 0x7ff7c29c7050     140702098681936        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x6a9878           6985848                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6abbd0           6994896                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6abb60           6994784                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7c29c14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7c29c10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7c29c149e` and is now `0x7ff7c29c10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 9c c2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `SF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+49
(gdb) continue
(gdb) set $eflags ^= 0x80
```

#### Step 14 of 18, line 71: `jl .main_Show`

*branch if it is less*

```text
(gdb) x/i $rip
=> 0x7ff7c29c1481 <main.main_Compare+14>:    jl     0x7ff7c29c1493 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c1483     <main.main_Compare+…
  rbx 0x7ff7c29c7050     140702098681936        r9  0x7ff7c29c7030     140702098681904        eflags 0x213              [ CF AF IF ]
  rcx 0x7ff7c29c3010     140702098665488        r10 0x32               50                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7cbbd0           8174544                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cbb60           8174432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7c29c7030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7c29c1481` and is now `0x7ff7c29c1483`. The instruction is 2 bytes long (`7c 10`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 18, line 72: `lea rcx, [Text_High]`

*expect that it is too high*

```text
(gdb) x/i $rip
=> 0x7ff7c29c1483 <main.main_Compare+16>:    lea    rcx,[rip+0x1b90]        # 0x7ff7c29c301a <Text_High>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c148a     <main.main_Compare+…
  rbx 0x7ff7c29c7050     140702098681936        r9  0x7ff7c29c7030     140702098681904        eflags 0x213              [ CF AF IF ]
* rcx 0x7ff7c29c301a     140702098665498        r10 0x32               50                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7cbbd0           8174544                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cbb60           8174432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7c29c7030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c29c301a` goes into `rcx`. This is the address of `Text_High`.
- **Registers:**  `rcx` was `0x7ff7c29c3010` and is now `0x7ff7c29c301a`. `rip` was `0x7ff7c29c1483` and is now `0x7ff7c29c148a`. The instruction is 7 bytes long (`48 8d 0d 90 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 18, line 73: `jg .main_Show`

*branch if it is greater*

```text
(gdb) x/i $rip
=> 0x7ff7c29c148a <main.main_Compare+23>:    jg     0x7ff7c29c1493 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c1493     <main.main_Show>
  rbx 0x7ff7c29c7050     140702098681936        r9  0x7ff7c29c7030     140702098681904        eflags 0x213              [ CF AF IF ]
  rcx 0x7ff7c29c301a     140702098665498        r10 0x32               50                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7cbbd0           8174544                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cbb60           8174432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7c29c7030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Show`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7c29c148a` and is now `0x7ff7c29c1493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. We only come there if we turn the jumps before it, too. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+49
(gdb) continue
(gdb) set $eflags ^= 0x80
(gdb) tbreak *main+58
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 17 of 18, line 73: `jg .main_Show`

*branch if it is greater*

```text
(gdb) x/i $rip
=> 0x7ff7c29c148a <main.main_Compare+23>:    jg     0x7ff7c29c1493 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c148c     <main.main_Compare+…
  rbx 0x7ff7c29c7050     140702098681936        r9  0x7ff7c29c7030     140702098681904        eflags 0x253              [ CF AF ZF IF ]
  rcx 0x7ff7c29c301a     140702098665498        r10 0x32               50                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x67bbd0           6798288                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67bb60           6798176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7c29c7030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7c29c148a` and is now `0x7ff7c29c148c`. The instruction is 2 bytes long (`7f 07`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 18, line 74: `lea rcx, [Text_Right]`

*it must be right*

```text
(gdb) x/i $rip
=> 0x7ff7c29c148c <main.main_Compare+25>:    lea    rcx,[rip+0x1b92]        # 0x7ff7c29c3025 <Text_Right>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c29c1493     <main.main_Show>
  rbx 0x7ff7c29c7050     140702098681936        r9  0x7ff7c29c7030     140702098681904        eflags 0x253              [ CF AF ZF IF ]
* rcx 0x7ff7c29c3025     140702098665509        r10 0x32               50                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x67bbd0           6798288                es     0x2b               43
  rbp 0x7ff7c29c7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67bb60           6798176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7c29c7030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7c29c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/45xb 0x7ff7c29c3000
0x7ff7c29c3000 <__data_start__>:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x7ff7c29c3008 <__data_start__+8>:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x7ff7c29c3010 <Text_Low>:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x7ff7c29c3018 <Text_Low+8>:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x7ff7c29c3020 <Text_High+6>:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x7ff7c29c3028 <Text_Right+3>:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c29c3025` goes into `rcx`. This is the address of `Text_Right`.
- **Registers:**  `rcx` was `0x7ff7c29c301a` and is now `0x7ff7c29c3025`. `rip` was `0x7ff7c29c148c` and is now `0x7ff7c29c1493`. The instruction is 7 bytes long (`48 8d 0d 92 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `guess.asm`: the source code

```nasm
;
; FILE: guess.asm
;
; DESCRIPTION:
; The finished project: guess the number.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input
extern time                                                     ; seconds since the year 1970

global main                                                     ; let the linker see main

HIGHEST                       equ 100                           ; largest secret number
TRIES                         equ 7                             ; how many guesses the player has

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Seed:
  dd        1                                                   ; where the row of numbers begins
Text_Start:
  db        "I think of a number from 1 to %d.", 10             ; first line
  db        "You have %d tries.", 10, 0                         ; second line
Text_Ask:
  db        "Guess %d: ", 0                                     ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Low:
  db        "Too low.", 10, 0                                   ; line for a small number
Text_High:
  db        "Too high.", 10, 0                                  ; line for a large number
Text_Won:
  db        "Right! Tries: %d", 10, 0                           ; line for the winner
Text_Lost:
  db        "It was %d. Next time!", 10, 0                      ; line for the loser

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Guess:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a number that looks like chance.
;
; @details The next number is calculated from the last one.
;
; @param   ecx  how many different numbers
; @retval  eax  a number from 0 to that count minus 1
;
Random:
.Random_Next:
  mov       ecx, ecx                                            ; keep the count
  imul      eax, [Seed], 1103515245                             ; mix the bits
  add       eax, 12345                                          ; and move them
  mov       [Seed], eax                                         ; keep it for the next time
.Random_Cut:
  shr       eax, 16                                             ; the upper bits are better mixed
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; edx is the remainder
  mov       eax, edx                                            ; give it back
  ret                                                           ; return to caller

;
; @brief   Asks until the player types a number.
;
; @details What scanf did not understand is thrown away, up to the Enter key.
;
; @param   ecx  number of the try
; @retval  eax  1 for a guess, 0 if there is no more input
;
Read_Guess:
.Read_Guess_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number of the try
.Read_Guess_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  mov       edx, ebx                                            ; load the number of the try
  call      printf                                              ; show it
  lea       rcx, [Format]                                       ; load address of the format
  lea       rdx, [Guess]                                        ; load address of the guess
  call      scanf                                               ; wait for the guess
  cmp       eax, 1                                              ; was one number understood?
  je        .Read_Guess_Pop_Registers                           ; yes, return 1
.Read_Guess_Clean:
  call      getchar                                             ; take one letter away
  cmp       eax, 10                                             ; was it the Enter key?
  je        .Read_Guess_Ask                                     ; yes, ask again
  cmp       eax, -1                                             ; is there no more input?
  jne       .Read_Guess_Clean                                   ; there is, take the next one away
  mov       eax, 0                                              ; nobody will answer any more
.Read_Guess_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Plays one game.
;
; @details ebx is the secret number, r12d is the number of the try.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
.main_Prepare:
  xor       ecx, ecx                                            ; time should only give it back
  call      time                                                ; seconds since 1970
  mov       [Seed], eax                                         ; begin the row at another place
  mov       ecx, HIGHEST                                        ; load the count of numbers
  call      Random                                              ; choose one
  lea       ebx, [rax+1]                                        ; from 1 to 100
  mov       r12d, 1                                             ; the first try
  lea       rcx, [Text_Start]                                   ; load address of the line
  mov       edx, HIGHEST                                        ; load the largest number
  mov       r8d, TRIES                                          ; load the number of tries
  call      printf                                              ; show it
.main_Next:
  mov       ecx, r12d                                           ; load the number of the try
  call      Read_Guess                                          ; ask the player
  cmp       eax, 0                                              ; is there no more input?
  je        .main_Lost                                          ; then the game is over
.main_Compare:
  lea       rcx, [Text_Low]                                     ; expect that it is too low
  cmp       [Guess], ebx                                        ; compare with the secret number
  je        .main_Won                                           ; branch if both are equal
  jl        .main_Hint                                          ; branch if it is less
  lea       rcx, [Text_High]                                    ; it is too high
.main_Hint:
  call      printf                                              ; show the hint
  inc       r12d                                                ; go to the next try
  cmp       r12d, TRIES                                         ; compare with the last one
  jle       .main_Next                                          ; repeat until all are used
.main_Lost:
  lea       rcx, [Text_Lost]                                    ; load address of the sad line
  mov       edx, ebx                                            ; load the secret number
  jmp       .main_Show                                          ; skip the other part
.main_Won:
  lea       rcx, [Text_Won]                                     ; load address of the good line
  mov       edx, r12d                                           ; load the number of tries
.main_Show:
  call      printf                                              ; show the last line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                     | **What it does**                                             |
| -------- | -------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern getchar`                             | `getchar` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                              | `printf` is not in this file. The linker finds it in a library. |
| 16       | `extern scanf`                               | `scanf` is not in this file. The linker finds it in a library. |
| 17       | `extern time`                                | `time` is not in this file. The linker finds it in a library. |
| 19       | `global main`                                | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `HIGHEST equ 100`                            | It gives a number a name: `HIGHEST` means `100` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `TRIES equ 7`                                | It gives a number a name: `TRIES` means `7` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `section .data`                              | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `Seed:`                                      | A name for the memory that follows. In the code, `Seed` is the address of its first byte, and `[Seed]` is what lies there. |
| 30       | `dd 1`                                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 31       | `Text_Start:`                                | A name for the memory that follows. In the code, `Text_Start` is the address of its first byte, and `[Text_Start]` is what lies there. |
| 32       | `db "I think of a number from 1 to %d.", 10` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. |
| 33       | `db "You have %d tries.", 10, 0`             | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `Text_Ask:`                                  | A name for the memory that follows. In the code, `Text_Ask` is the address of its first byte, and `[Text_Ask]` is what lies there. |
| 35       | `db "Guess %d: ", 0`                         | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `Format:`                                    | A name for the memory that follows. In the code, `Format` is the address of its first byte, and `[Format]` is what lies there. |
| 37       | `db "%d", 0`                                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `Text_Low:`                                  | A name for the memory that follows. In the code, `Text_Low` is the address of its first byte, and `[Text_Low]` is what lies there. |
| 39       | `db "Too low.", 10, 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 40       | `Text_High:`                                 | A name for the memory that follows. In the code, `Text_High` is the address of its first byte, and `[Text_High]` is what lies there. |
| 41       | `db "Too high.", 10, 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 42       | `Text_Won:`                                  | A name for the memory that follows. In the code, `Text_Won` is the address of its first byte, and `[Text_Won]` is what lies there. |
| 43       | `db "Right! Tries: %d", 10, 0`               | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 44       | `Text_Lost:`                                 | A name for the memory that follows. In the code, `Text_Lost` is the address of its first byte, and `[Text_Lost]` is what lies there. |
| 45       | `db "It was %d. Next time!", 10, 0`          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 51       | `section .bss`                               | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 52       | `Guess:`                                     | A name for the memory that follows. In the code, `Guess` is the address of its first byte, and `[Guess]` is what lies there. |
| 53       | `resd 1`                                     | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 59       | `section .text`                              | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 69       | `Random:`                                    | The function `Random` begins here. What it does: Gives a number that looks like chance. |
| 70       | `.Random_Next:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Random_Next`. |
| 71       | `mov ecx, ecx`                               | It copies the number in `ecx` into `ecx`. `ecx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 72       | `imul eax, [Seed], 1103515245`               | It multiplies the number in memory at the place that is called `Seed` by 1103515245 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 73       | `add eax, 12345`                             | It adds the number 12345 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 74       | `mov [Seed], eax`                            | It copies the number in `eax` into the memory at the place that is called `Seed` (4 bytes). The old number there is gone. No flag changes. |
| 75       | `.Random_Cut:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Random_Cut`. |
| 76       | `shr eax, 16`                                | It moves all bits of `eax` 16 places to the right. Zeros come in at the left. That is the same as dividing by 65536, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 77       | `xor edx, edx`                               | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 78       | `div ecx`                                    | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 79       | `mov eax, edx`                               | It copies the number in `edx` into `eax`. `edx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 80       | `ret`                                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 90       | `Read_Guess:`                                | The function `Read_Guess` begins here. What it does: Asks until the player types a number. |
| 91       | `.Read_Guess_Push_Registers:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Guess_Push_Registers`. |
| 92       | `push rbx`                                   | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 93       | `sub rsp, 32`                                | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 94       | `mov ebx, ecx`                               | It copies the number in `ecx` into `ebx`. `ecx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 95       | `.Read_Guess_Ask:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Guess_Ask`. |
| 96       | `lea rcx, [Text_Ask]`                        | It works out the address of `Text_Ask` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 97       | `mov edx, ebx`                               | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 98       | `call printf`                                | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 99       | `lea rcx, [Format]`                          | It works out the address of `Format` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 100      | `lea rdx, [Guess]`                           | It works out the address of `Guess` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 101      | `call scanf`                                 | It calls the function `scanf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `scanf`. When `scanf` is done, its `ret` comes back to the next line. What `scanf` does: reads and understands input. |
| 102      | `cmp eax, 1`                                 | It compares the number in `eax` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 103      | `je .Read_Guess_Pop_Registers`               | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Read_Guess_Pop_Registers`. If no, it simply goes on with the next line. |
| 104      | `.Read_Guess_Clean:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Guess_Clean`. |
| 105      | `call getchar`                               | It calls the function `getchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `getchar`. When `getchar` is done, its `ret` comes back to the next line. What `getchar` does: reads one letter. |
| 106      | `cmp eax, 10`                                | It compares the number in `eax` (4 bytes) with the number 10. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 107      | `je .Read_Guess_Ask`                         | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Read_Guess_Ask`. If no, it simply goes on with the next line. |
| 108      | `cmp eax, -1`                                | It compares the number in `eax` (4 bytes) with the number -1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 109      | `jne .Read_Guess_Clean`                      | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Read_Guess_Clean`. If no, it simply goes on with the next line. |
| 110      | `mov eax, 0`                                 | It puts the number 0 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 111      | `.Read_Guess_Pop_Registers:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Guess_Pop_Registers`. |
| 112      | `add rsp, 32`                                | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 113      | `pop rbx`                                    | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 114      | `ret`                                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 124      | `main:`                                      | The function `main` begins here. What it does: Plays one game. |
| 125      | `.main_Push_Registers:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 126      | `push rbx`                                   | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 127      | `push r12`                                   | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 128      | `sub rsp, 40`                                | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 129      | `.main_Prepare:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Prepare`. |
| 130      | `xor ecx, ecx`                               | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 131      | `call time`                                  | It calls the function `time`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `time`. When `time` is done, its `ret` comes back to the next line. What `time` does: seconds since the year 1970. |
| 132      | `mov [Seed], eax`                            | It copies the number in `eax` into the memory at the place that is called `Seed` (4 bytes). The old number there is gone. No flag changes. |
| 133      | `mov ecx, HIGHEST`                           | It puts the number `HIGHEST` (that is 100) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 134      | `call Random`                                | It calls the function `Random`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Random`. When `Random` is done, its `ret` comes back to the next line. What `Random` does: Gives a number that looks like chance. |
| 135      | `lea ebx, [rax+1]`                           | It works out the address in `rax` plus 1 and puts this address into `ebx`. It only calculates: it does not read the memory. No flag changes. |
| 136      | `mov r12d, 1`                                | It puts the number 1 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 137      | `lea rcx, [Text_Start]`                      | It works out the address of `Text_Start` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 138      | `mov edx, HIGHEST`                           | It puts the number `HIGHEST` (that is 100) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 139      | `mov r8d, TRIES`                             | It puts the number `TRIES` (that is 7) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 140      | `call printf`                                | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 141      | `.main_Next:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 142      | `mov ecx, r12d`                              | It copies the number in `r12d` into `ecx`. `r12d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 143      | `call Read_Guess`                            | It calls the function `Read_Guess`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Guess`. When `Read_Guess` is done, its `ret` comes back to the next line. What `Read_Guess` does: Asks until the player types a number. |
| 144      | `cmp eax, 0`                                 | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 145      | `je .main_Lost`                              | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Lost`. If no, it simply goes on with the next line. |
| 146      | `.main_Compare:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Compare`. |
| 147      | `lea rcx, [Text_Low]`                        | It works out the address of `Text_Low` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 148      | `cmp [Guess], ebx`                           | It compares the number in memory at the place that is called `Guess` (4 bytes) with the number in `ebx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 149      | `je .main_Won`                               | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Won`. If no, it simply goes on with the next line. |
| 150      | `jl .main_Hint`                              | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Hint`. If no, it simply goes on with the next line. |
| 151      | `lea rcx, [Text_High]`                       | It works out the address of `Text_High` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 152      | `.main_Hint:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Hint`. |
| 153      | `call printf`                                | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 154      | `inc r12d`                                   | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 155      | `cmp r12d, TRIES`                            | It compares the number in `r12d` (4 bytes) with the number `TRIES` (that is 7). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 156      | `jle .main_Next`                             | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 157      | `.main_Lost:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Lost`. |
| 158      | `lea rcx, [Text_Lost]`                       | It works out the address of `Text_Lost` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 159      | `mov edx, ebx`                               | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 160      | `jmp .main_Show`                             | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 161      | `.main_Won:`                                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Won`. |
| 162      | `lea rcx, [Text_Won]`                        | It works out the address of `Text_Won` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 163      | `mov edx, r12d`                              | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 164      | `.main_Show:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 165      | `call printf`                                | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 166      | `.main_Pop_Registers:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 167      | `xor eax, eax`                               | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 168      | `add rsp, 40`                                | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 169      | `pop r12`                                    | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 170      | `pop rbx`                                    | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 171      | `ret`                                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `guess` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK043
PS> nasm -f win64 guess.asm
PS> gcc guess.obj -o guess.exe
PS> gdb -q .\guess.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run < guess.in
Breakpoint 1, 0x00007ff7b5c614b8 in main ()
(gdb) x/i $rip
=> 0x7ff7b5c614b8 <main>:    push   rbx
```

This program waits for the keyboard. Here nobody types anything, so the file is empty. It lies in the file `guess.in` next to the program. The sign `<` gives this file to the program instead of the keyboard, so that you see the same steps as in the book. `gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 43 guess
```

#### Step 1 of 70, line 126: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614b8 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b5c67190     140701883330960        r8  0x67b100           6795520              * rip    0x7ff7b5c614b9     <main+1>
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x67c090           6799504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7b5c61550
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7b5c67050` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7b5c614b8` and is now `0x7ff7b5c614b9`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `50 70 c6 b5 f7 7f 00 00`. As a number that is `0x7ff7b5c67050`.

#### Step 2 of 70, line 127: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614b9 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b5c67190     140701883330960        r8  0x67b100           6795520              * rip    0x7ff7b5c614bb     <main+3>
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x67c090           6799504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
0x5ffe88:    0x00007ff7b5c610c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7b5c61550    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7b5c614b9` and is now `0x7ff7b5c614bb`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 70, line 128: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614bb <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b5c67190     140701883330960        r8  0x67b100           6795520              * rip    0x7ff7b5c614bf     <main.main_Prepare>
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x67c090           6799504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b5c67050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff7b5c614bb` and is now `0x7ff7b5c614bf`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 70, line 130: `xor ecx, ecx`

*time should only give it back*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614bf <main.main_Prepare>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b5c67190     140701883330960        r8  0x67b100           6795520              * rip    0x7ff7b5c614c1     <main.main_Prepare+…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168              * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x67c090           6799504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b5c67050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held `1`.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff7b5c614bf` and is now `0x7ff7b5c614c1`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 70, line 131: `call time`

*seconds since 1970*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614c1 <main.main_Prepare+2>:    call   0x7ff7b5c62860 <time>
(gdb) nexti
(gdb) info registers
* rax 0x6b3187a4         1798408100           * r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c614c6     <main.main_Prepare+…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168              * eflags 0x202              [ IF ]
* rcx 0x6b3187a4         1798408100             r10 0x56b91d3dadba     95353059519930         cs     0x33               51
* rdx 0x6b3187a4         1798408100             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It calls a function that we did not write: `time`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x6b3187a4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7b5c67190` and is now `0x6b3187a4`. `rcx` was `0x0` and is now `0x6b3187a4`. `rdx` was `0x67c090` and is now `0x6b3187a4`. `r8` was `0x67b100` and is now `0x3fe46d2835b944`. `rip` was `0x7ff7b5c614c1` and is now `0x7ff7b5c614c6`. The instruction is 5 bytes long (`e8 9a 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 70, line 132: `mov [Seed], eax`

*begin the row at another place*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614c6 <main.main_Prepare+7>:    mov    DWORD PTR [rip+0x1b34],eax        # 0x7ff7b5c63000 <__data_start__>
(gdb) x/4xb 0x7ff7b5c63000
0x7ff7b5c63000 <__data_start__>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6b3187a4         1798408100             r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c614cc     <main.main_Prepare+…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168                eflags 0x202              [ IF ]
  rcx 0x6b3187a4         1798408100             r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x6b3187a4         1798408100             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
(gdb) x/4xb 0x7ff7b5c63000
0x7ff7b5c63000 <__data_start__>:    0xa4    0x87    0x31    0x6b
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7b5c63000`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is `0x6b3187a4`. Before, the memory at `[Seed]` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7b5c614c6` and is now `0x7ff7b5c614cc`. The instruction is 6 bytes long (`89 05 34 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7b5c63000` (`Seed`) were `01 00 00 00` and are now `a4 87 31 6b`. The lowest byte stands first. As a number that is `0x6b3187a4`.

#### Step 7 of 70, line 133: `mov ecx, HIGHEST`

*load the count of numbers*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614cc <main.main_Prepare+13>:    mov    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x6b3187a4         1798408100             r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c614d1     <main.main_Prepare+…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168                eflags 0x202              [ IF ]
* rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x6b3187a4         1798408100             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It puts the number 100 (in hex `0x64`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x6b3187a4`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x6b3187a4` and is now `0x64`. `rip` was `0x7ff7b5c614cc` and is now `0x7ff7b5c614d1`. The instruction is 5 bytes long (`b9 64 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 70, line 134: `call Random`

*choose one*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614d1 <main.main_Prepare+18>:    call   0x7ff7b5c61450 <Random.Random_Next>
(gdb) stepi
(gdb) info registers
  rax 0x6b3187a4         1798408100             r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c61450     <Random.Random_Next>
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168                eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x6b3187a4         1798408100             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b5c614d6    0x01dd964bfd743944
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b5c614d6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Random`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7b5c614d1` and is now `0x7ff7b5c61450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `d6 14 c6 b5 f7 7f 00 00`. As a number that is `0x7ff7b5c614d6`.

#### Step 9 of 70, line 71: `mov ecx, ecx`

*keep the count*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61450 <Random.Random_Next>:    mov    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x6b3187a4         1798408100             r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c61452     <Random.Random_Next…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168                eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x6b3187a4         1798408100             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b5c614d6    0x01dd964bfd743944
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
```

- **What:** It copies 4 bytes from `ecx` into `ecx`. The number is 100 (in hex `0x64`). The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b5c61450` and is now `0x7ff7b5c61452`. The instruction is 2 bytes long (`89 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 70, line 72: `imul eax, [Seed], 1103515245`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61452 <Random.Random_Next+2>:    imul   eax,DWORD PTR [rip+0x1ba4],0x41c64e6d        # 0x7ff7b5c63000 <__data_start__>
(gdb) x/4xb 0x7ff7b5c63000
0x7ff7b5c63000 <__data_start__>:    0xa4    0x87    0x31    0x6b
(gdb) stepi
(gdb) info registers
* rax 0x4842b8d4         1212332244             r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c6145c     <Random.Random_Next…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168              * eflags 0xa07              [ CF PF IF OF ]
  rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x6b3187a4         1798408100             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b5c614d6    0x01dd964bfd743944
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
(gdb) x/4xb 0x7ff7b5c63000
0x7ff7b5c63000 <__data_start__>:    0xa4    0x87    0x31    0x6b
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7b5c63000`. That is the place that we call `Seed`. It multiplies with a sign: 0x6b3187a4 × 0x41c64e6d = 0x4842b8d4. The result goes into `eax`.
- **Registers:**  `rax` was `0x6b3187a4` and is now `0x4842b8d4`. `rip` was `0x7ff7b5c61452` and is now `0x7ff7b5c6145c`. The instruction is 10 bytes long (`69 05 a4 1b 00 00 6d 4e c6 41`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the result did not fit. The other flags have no meaning after `imul`. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x7ff7b5c63000` (`Seed`): `a4 87 31 6b`. The lowest byte stands first. Reading does not change them. As a number that is `0x6b3187a4`.

#### Step 11 of 70, line 73: `add eax, 12345`

*and move them*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6145c <Random.Random_Next+12>:    add    eax,0x3039
(gdb) stepi
(gdb) info registers
* rax 0x4842e90d         1212344589             r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c61461     <Random.Random_Next…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168              * eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x6b3187a4         1798408100             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b5c614d6    0x01dd964bfd743944
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
```

- **What:** `eax` held `0x4842b8d4`. The processor calculates 0x4842b8d4 + 12345 = 0x4842e90d and puts the result into `eax`.
- **Registers:**  `rax` was `0x4842b8d4` and is now `0x4842e90d`. `rip` was `0x7ff7b5c6145c` and is now `0x7ff7b5c61461`. The instruction is 5 bytes long (`05 39 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 12 of 70, line 74: `mov [Seed], eax`

*keep it for the next time*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61461 <Random.Random_Next+17>:    mov    DWORD PTR [rip+0x1b99],eax        # 0x7ff7b5c63000 <__data_start__>
(gdb) x/4xb 0x7ff7b5c63000
0x7ff7b5c63000 <__data_start__>:    0xa4    0x87    0x31    0x6b
(gdb) stepi
(gdb) info registers
  rax 0x4842e90d         1212344589             r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c61467     <Random.Random_Cut>
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168                eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x6b3187a4         1798408100             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b5c614d6    0x01dd964bfd743944
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
(gdb) x/4xb 0x7ff7b5c63000
0x7ff7b5c63000 <__data_start__>:    0x0d    0xe9    0x42    0x48
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7b5c63000`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is `0x4842e90d`. Before, the memory at `[Seed]` held `0x6b3187a4`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7b5c61461` and is now `0x7ff7b5c61467`. The instruction is 6 bytes long (`89 05 99 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7b5c63000` (`Seed`) were `a4 87 31 6b` and are now `0d e9 42 48`. The lowest byte stands first. As a number that is `0x4842e90d`.

#### Step 13 of 70, line 76: `shr eax, 16`

*the upper bits are better mixed*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61467 <Random.Random_Cut>:    shr    eax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x4842             18498                  r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c6146a     <Random.Random_Cut+…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168              * eflags 0x207              [ CF PF IF ]
  rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x6b3187a4         1798408100             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b5c614d6    0x01dd964bfd743944
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
```

- **What:** It moves all bits of `eax` 16 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0100 1000 0100 0010 1110 1001 0000 1101 before = 0x4842e90d0000 0000 0000 0000 0100 1000 0100 0010 after = 18498`
- **Registers:**  `rax` was `0x4842e90d` and is now `0x4842`. `rip` was `0x7ff7b5c61467` and is now `0x7ff7b5c6146a`. The instruction is 3 bytes long (`c1 e8 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 70, line 77: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6146a <Random.Random_Cut+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x4842             18498                  r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c6146c     <Random.Random_Cut+…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168              * eflags 0x246              [ PF ZF IF ]
  rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b5c614d6    0x01dd964bfd743944
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0x6b3187a4`.
- **Registers:**  `rdx` was `0x6b3187a4` and is now `0x0`. `rip` was `0x7ff7b5c6146a` and is now `0x7ff7b5c6146c`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 70, line 78: `div ecx`

*edx is the remainder*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6146c <Random.Random_Cut+5>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0xb8               184                    r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c6146e     <Random.Random_Cut+…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168                eflags 0x246              [ PF ZF IF ]
  rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
* rdx 0x62               98                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b5c614d6    0x01dd964bfd743944
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 18498. It is divided by `ecx`, which is 100. Division gives two results: 18498 : 100 = 184, remainder 98. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x4842` and is now `0xb8`. `rdx` was `0x0` and is now `0x62`. `rip` was `0x7ff7b5c6146c` and is now `0x7ff7b5c6146e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 70, line 79: `mov eax, edx`

*give it back*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6146e <Random.Random_Cut+7>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x62               98                     r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c61470     <Random.Random_Cut+…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168                eflags 0x246              [ PF ZF IF ]
  rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x62               98                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b5c614d6    0x01dd964bfd743944
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is 98 (in hex `0x62`). Before, `eax` held 184 (in hex `0xb8`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xb8` and is now `0x62`. `rip` was `0x7ff7b5c6146e` and is now `0x7ff7b5c61470`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 70, line 80: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61470 <Random.Random_Cut+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x62               98                     r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c614d6     <main.main_Prepare+…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x67d2c8           6804168                eflags 0x246              [ PF ZF IF ]
  rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x62               98                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b5c614d6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7b5c61470` and is now `0x7ff7b5c614d6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `d6 14 c6 b5 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 18 of 70, line 135: `lea ebx, [rax+1]`

*from 1 to 100*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614d6 <main.main_Prepare+23>:    lea    ebx,[rax+0x1]
(gdb) stepi
(gdb) info registers
  rax 0x62               98                     r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c614d9     <main.main_Prepare+…
* rbx 0x63               99                     r9  0x67d2c8           6804168                eflags 0x246              [ PF ZF IF ]
  rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x62               98                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds 98 (in hex `0x62`). The result 99 (in hex `0x63`) goes into `ebx`.
- **Registers:**  `rbx` was `0x7ff7b5c67050` and is now `0x63`. `rip` was `0x7ff7b5c614d6` and is now `0x7ff7b5c614d9`. The instruction is 3 bytes long (`8d 58 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 70, line 136: `mov r12d, 1`

*the first try*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614d9 <main.main_Prepare+26>:    mov    r12d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x62               98                     r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c614df     <main.main_Prepare+…
  rbx 0x63               99                     r9  0x67d2c8           6804168                eflags 0x246              [ PF ZF IF ]
  rcx 0x64               100                    r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x62               98                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It puts the number `1` into `r12d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b5c614d9` and is now `0x7ff7b5c614df`. The instruction is 6 bytes long (`41 bc 01 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 70, line 137: `lea rcx, [Text_Start]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614df <main.main_Prepare+32>:    lea    rcx,[rip+0x1b1e]        # 0x7ff7b5c63004 <Text_Start>
(gdb) stepi
(gdb) info registers
  rax 0x62               98                     r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c614e6     <main.main_Prepare+…
  rbx 0x63               99                     r9  0x67d2c8           6804168                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7b5c63004     140701883314180        r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x62               98                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b5c63004` goes into `rcx`. This is the address of `Text_Start`.
- **Registers:**  `rcx` was `0x64` and is now `0x7ff7b5c63004`. `rip` was `0x7ff7b5c614df` and is now `0x7ff7b5c614e6`. The instruction is 7 bytes long (`48 8d 0d 1e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 70, line 138: `mov edx, HIGHEST`

*load the largest number*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614e6 <main.main_Prepare+39>:    mov    edx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x62               98                     r8  0x3fe46d2835b944   17984081009948996    * rip    0x7ff7b5c614eb     <main.main_Prepare+…
  rbx 0x63               99                     r9  0x67d2c8           6804168                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b5c63004     140701883314180        r10 0x56b91d3dadba     95353059519930         cs     0x33               51
* rdx 0x64               100                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It puts the number 100 (in hex `0x64`) into `edx`. That fills 4 bytes. Before, `edx` held 98 (in hex `0x62`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x62` and is now `0x64`. `rip` was `0x7ff7b5c614e6` and is now `0x7ff7b5c614eb`. The instruction is 5 bytes long (`ba 64 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 70, line 139: `mov r8d, TRIES`

*load the number of tries*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614eb <main.main_Prepare+44>:    mov    r8d,0x7
(gdb) stepi
(gdb) info registers
  rax 0x62               98                   * r8  0x7                7                    * rip    0x7ff7b5c614f1     <main.main_Prepare+…
  rbx 0x63               99                     r9  0x67d2c8           6804168                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b5c63004     140701883314180        r10 0x56b91d3dadba     95353059519930         cs     0x33               51
  rdx 0x64               100                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It puts the number `7` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x2835b944`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x3fe46d2835b944` and is now `0x7`. `rip` was `0x7ff7b5c614eb` and is now `0x7ff7b5c614f1`. The instruction is 6 bytes long (`41 b8 07 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 70, line 140: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614f1 <main.main_Prepare+50>:    call   0x7ff7b5c626f0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x35               53                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c614f6     <main.main_Next>
  rbx 0x63               99                   * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000067d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 53 (in hex `0x35`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x62` and is now `0x35`. `rcx` was `0x7ff7b5c63004` and is now `0x5ffda0`. `rdx` was `0x64` and is now `0x10000`. `r8` was `0x7` and is now `0x7ffffffffffffffc`. `r9` was `0x67d2c8` and is now `0x2042`. `r10` was `0x56b91d3dadba` and is now `0x5ffa6f`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff7b5c614f1` and is now `0x7ff7b5c614f6`. The instruction is 5 bytes long (`e8 fa 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 70, line 142: `mov ecx, r12d`

*load the number of the try*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614f6 <main.main_Next>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c614f9     <main.main_Next+3>
  rbx 0x63               99                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000067d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `1`. Before, `ecx` held `0x5ffda0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x1`. `rip` was `0x7ff7b5c614f6` and is now `0x7ff7b5c614f9`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 70, line 143: `call Read_Guess`

*ask the player*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614f9 <main.main_Next+3>:    call   0x7ff7b5c61471 <Read_Guess.Read_Guess_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61471     <Read_Guess.Read_Gu…
  rbx 0x63               99                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b5c614fe    0x01dd964bfd743944
0x5ffe58:    0x0000000000000064    0x0000000000000007
0x5ffe68:    0x000000000067d2c8    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b5c614fe`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Read_Guess`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7b5c614f9` and is now `0x7ff7b5c61471`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `fe 14 c6 b5 f7 7f 00 00`. As a number that is `0x7ff7b5c614fe`.

#### Step 26 of 70, line 92: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61471 <Read_Guess.Read_Guess_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61472     <Read_Guess.Read_Gu…
  rbx 0x63               99                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000067d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 99 (in hex `0x63`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff7b5c61471` and is now `0x7ff7b5c61472`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `63 00 00 00 00 00 00 00`. As a number that is 99 (in hex `0x63`).

#### Step 27 of 70, line 93: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61472 <Read_Guess.Read_Guess_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61476     <Read_Guess.Read_Gu…
  rbx 0x63               99                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe58
0x5ffe30:    0x0000000000000063    0x0000000000000001
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff7b5c61472` and is now `0x7ff7b5c61476`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 70, line 94: `mov ebx, ecx`

*keep the number of the try*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61476 <Read_Guess.Read_Guess_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61478     <Read_Guess.Read_Gu…
* rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe58
0x5ffe30:    0x0000000000000063    0x0000000000000001
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `1`. Before, `ebx` held 99 (in hex `0x63`). That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x63` and is now `0x1`. `rip` was `0x7ff7b5c61476` and is now `0x7ff7b5c61478`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 70, line 96: `lea rcx, [Text_Ask]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61478 <Read_Guess.Read_Guess_Ask>:    lea    rcx,[rip+0x1bbb]        # 0x7ff7b5c6303a <Text_Ask>
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c6147f     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7b5c6303a     140701883314234        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe58
0x5ffe30:    0x0000000000000063    0x0000000000000001
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b5c6303a` goes into `rcx`. This is the address of `Text_Ask`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7b5c6303a`. `rip` was `0x7ff7b5c61478` and is now `0x7ff7b5c6147f`. The instruction is 7 bytes long (`48 8d 0d bb 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 70, line 97: `mov edx, ebx`

*load the number of the try*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6147f <Read_Guess.Read_Guess_Ask+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61481     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7b5c6303a     140701883314234        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe58
0x5ffe30:    0x0000000000000063    0x0000000000000001
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7b5c6147f` and is now `0x7ff7b5c61481`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 70, line 98: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61481 <Read_Guess.Read_Guess_Ask+9>:    call   0x7ff7b5c626f0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61486     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000001
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x35` and is now `0x9`. `rcx` was `0x7ff7b5c6303a` and is now `0x5ffd70`. `rdx` was `0x1` and is now `0x10000`. `r10` was `0x5ffa6f` and is now `0x5ffa3f`. `r11` was `0x5ffca0` and is now `0x5ffc70`. `rip` was `0x7ff7b5c61481` and is now `0x7ff7b5c61486`. The instruction is 5 bytes long (`e8 6a 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 70, line 99: `lea rcx, [Format]`

*load address of the format*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61486 <Read_Guess.Read_Guess_Ask+14>:    lea    rcx,[rip+0x1bb8]        # 0x7ff7b5c63045 <Format>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c6148d     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff7b5c63045     140701883314245        r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000001
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b5c63045` goes into `rcx`. This is the address of `Format`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff7b5c63045`. `rip` was `0x7ff7b5c61486` and is now `0x7ff7b5c6148d`. The instruction is 7 bytes long (`48 8d 0d b8 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 70, line 100: `lea rdx, [Guess]`

*load address of the guess*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6148d <Read_Guess.Read_Guess_Ask+21>:    lea    rdx,[rip+0x5b9c]        # 0x7ff7b5c67030 <Guess>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61494     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7b5c63045     140701883314245        r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x7ff7b5c67030     140701883330608        r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000001
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b5c67030` goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7b5c67030`. `rip` was `0x7ff7b5c6148d` and is now `0x7ff7b5c61494`. The instruction is 7 bytes long (`48 8d 15 9c 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 70, line 101: `call scanf`

*wait for the guess*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61494 <Read_Guess.Read_Guess_Ask+28>:    call   0x7ff7b5c626a0 <scanf>
(gdb) nexti
(gdb) info registers
* rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61499     <Read_Guess.Read_Gu…
  rbx 0x1                1                    * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00007ff7b5c67030
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** It calls a function that we did not write: `scanf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0xffffffff`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x9` and is now `0xffffffff`. `rcx` was `0x7ff7b5c63045` and is now `0x0`. `rdx` was `0x7ff7b5c67030` and is now `0x10000`. `r9` was `0x2042` and is now `0x0`. `r10` was `0x5ffa3f` and is now `0x0`. `r11` was `0x5ffc70` and is now `0x5ffd10`. `rip` was `0x7ff7b5c61494` and is now `0x7ff7b5c61499`. The instruction is 5 bytes long (`e8 07 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 70, line 102: `cmp eax, 1`

*was one number understood?*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61499 <Read_Guess.Read_Guess_Ask+33>:    cmp    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c6149c     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x282              [ SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00007ff7b5c67030
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** `cmp` compares `eax`, which holds `0xffffffff` (with a sign that is -1), with the number `1`. Secretly it subtracts: -1 − 1 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b5c61499` and is now `0x7ff7b5c6149c`. The instruction is 3 bytes long (`83 f8 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 70, line 103: `je .Read_Guess_Pop_Registers`

*yes, return 1*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6149c <Read_Guess.Read_Guess_Ask+36>:    je     0x7ff7b5c614b2 <Read_Guess.Read_Guess_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c6149e     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x0                0                      eflags 0x282              [ SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00007ff7b5c67030
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b5c6149c` and is now `0x7ff7b5c6149e`. The instruction is 2 bytes long (`74 14`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 70, line 105: `call getchar`

*take one letter away*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6149e <Read_Guess.Read_Guess_Clean>:    call   0x7ff7b5c628a8 <getchar>
(gdb) nexti
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c614a3     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x0000000000000001    0x0000000000002042
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** It calls a function that we did not write: `getchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0xffffffff`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x5ffd10` and is now `0x246`. `rip` was `0x7ff7b5c6149e` and is now `0x7ff7b5c614a3`. The instruction is 5 bytes long (`e8 05 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 70, line 106: `cmp eax, 10`

*was it the Enter key?*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614a3 <Read_Guess.Read_Guess_Clean+5>:    cmp    eax,0xa
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c614a6     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x286              [ PF SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x0000000000000001    0x0000000000002042
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** `cmp` compares `eax`, which holds `0xffffffff` (with a sign that is -1), with the number 10 (in hex `0xa`). Secretly it subtracts: -1 − 10 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b5c614a3` and is now `0x7ff7b5c614a6`. The instruction is 3 bytes long (`83 f8 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 70, line 107: `je .Read_Guess_Ask`

*yes, ask again*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614a6 <Read_Guess.Read_Guess_Clean+8>:    je     0x7ff7b5c61478 <Read_Guess.Read_Guess_Ask>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c614a8     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x0                0                      eflags 0x286              [ PF SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x0000000000000001    0x0000000000002042
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b5c614a6` and is now `0x7ff7b5c614a8`. The instruction is 2 bytes long (`74 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 70, line 108: `cmp eax, -1`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614a8 <Read_Guess.Read_Guess_Clean+10>:    cmp    eax,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c614ab     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x0000000000000001    0x0000000000002042
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** `cmp` compares `eax`, which holds `0xffffffff` (with a sign that is -1), with the number `0xffffffff`. Secretly it subtracts: -1 − -1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b5c614a8` and is now `0x7ff7b5c614ab`. The instruction is 3 bytes long (`83 f8 ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 70, line 109: `jne .Read_Guess_Clean`

*there is, take the next one away*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614ab <Read_Guess.Read_Guess_Clean+13>:    jne    0x7ff7b5c6149e <Read_Guess.Read_Guess_Clean>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c614ad     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x0000000000000001    0x0000000000002042
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b5c614ab` and is now `0x7ff7b5c614ad`. The instruction is 2 bytes long (`75 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 70, line 110: `mov eax, 0`

*nobody will answer any more*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614ad <Read_Guess.Read_Guess_Clean+15>:    mov    eax,0x0
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c614b2     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x0000000000000001    0x0000000000002042
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
```

- **What:** It puts the number `0` into `eax`. That fills 4 bytes. Before, `eax` held `0xffffffff` (with a sign that is -1). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xffffffff` and is now `0x0`. `rip` was `0x7ff7b5c614ad` and is now `0x7ff7b5c614b2`. The instruction is 5 bytes long (`b8 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 70, line 112: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614b2 <Read_Guess.Read_Guess_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c614b6     <Read_Guess.Read_Gu…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000063    0x00007ff7b5c614fe
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000067d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff7b5c614b2` and is now `0x7ff7b5c614b6`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 44 of 70, line 113: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614b6 <Read_Guess.Read_Guess_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c614b7     <Read_Guess.Read_Gu…
* rbx 0x63               99                     r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b5c614fe    0x01dd964bfd743944
0x5ffe58:    0x0000000000000064    0x0000000000000007
0x5ffe68:    0x000000000067d2c8    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 99 (in hex `0x63`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rbx` was `0x1` and is now `0x63`. `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff7b5c614b6` and is now `0x7ff7b5c614b7`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `63 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 70, line 114: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614b7 <Read_Guess.Read_Guess_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c614fe     <main.main_Next+8>
  rbx 0x63               99                     r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000067d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b5c614fe`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7b5c614b7` and is now `0x7ff7b5c614fe`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `fe 14 c6 b5 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 70, line 144: `cmp eax, 0`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x7ff7b5c614fe <main.main_Next+8>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61501     <main.main_Next+11>
  rbx 0x63               99                     r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000067d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b5c614fe` and is now `0x7ff7b5c61501`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 70, line 145: `je .main_Lost`

*then the game is over*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61501 <main.main_Next+11>:    je     0x7ff7b5c61529 <main.main_Lost>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61529     <main.main_Lost>
  rbx 0x63               99                     r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000067d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Lost`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7b5c61501` and is now `0x7ff7b5c61529`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 70, line 158: `lea rcx, [Text_Lost]`

*load address of the sad line*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61529 <main.main_Lost>:    lea    rcx,[rip+0x1b3f]        # 0x7ff7b5c6306f <Text_Lost>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61530     <main.main_Lost+7>
  rbx 0x63               99                     r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7b5c6306f     140701883314287        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000067d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b5c6306f` goes into `rcx`. This is the address of `Text_Lost`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff7b5c6306f`. `rip` was `0x7ff7b5c61529` and is now `0x7ff7b5c61530`. The instruction is 7 bytes long (`48 8d 0d 3f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 70, line 159: `mov edx, ebx`

*load the secret number*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61530 <main.main_Lost+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61532     <main.main_Lost+9>
  rbx 0x63               99                     r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b5c6306f     140701883314287        r10 0x0                0                      cs     0x33               51
* rdx 0x63               99                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000067d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 99 (in hex `0x63`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x63`. `rip` was `0x7ff7b5c61530` and is now `0x7ff7b5c61532`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 70, line 160: `jmp .main_Show`

*skip the other part*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61532 <main.main_Lost+9>:    jmp    0x7ff7b5c6153e <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c6153e     <main.main_Show>
  rbx 0x63               99                     r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b5c6306f     140701883314287        r10 0x0                0                      cs     0x33               51
  rdx 0x63               99                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000067d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7b5c61532` and is now `0x7ff7b5c6153e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 70, line 165: `call printf`

*show the last line*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6153e <main.main_Show>:    call   0x7ff7b5c626f0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61543     <main.main_Pop_Regi…
  rbx 0x63               99                   * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000063
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rcx` was `0x7ff7b5c6306f` and is now `0x5ffda0`. `rdx` was `0x63` and is now `0x10000`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa6e`. `r11` was `0x246` and is now `0x5ffca0`. `rip` was `0x7ff7b5c6153e` and is now `0x7ff7b5c61543`. The instruction is 5 bytes long (`e8 ad 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 70, line 167: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61543 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61545     <main.main_Pop_Regi…
  rbx 0x63               99                     r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd743944    0x0000000000000063
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 22 (in hex `0x16`).
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rip` was `0x7ff7b5c61543` and is now `0x7ff7b5c61545`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 70, line 168: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61545 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61549     <main.main_Pop_Regi…
  rbx 0x63               99                     r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7b5c67050
0x5ffe88:    0x00007ff7b5c610c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7b5c61550    0x00000000005ffedc
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff7b5c61545` and is now `0x7ff7b5c61549`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 54 of 70, line 169: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61549 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c6154b     <main.main_Pop_Regi…
  rbx 0x63               99                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7b5c61550
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `rip` was `0x7ff7b5c61549` and is now `0x7ff7b5c6154b`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 55 of 70, line 170: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6154b <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c6154c     <main.main_Pop_Regi…
* rbx 0x7ff7b5c67050     140701883330640        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7b5c610c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7b5c61550    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7b5c67050`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x63` and is now `0x7ff7b5c67050`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7b5c6154b` and is now `0x7ff7b5c6154c`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `50 70 c6 b5 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 56 of 70, line 171: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6154c <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c610c9     <__tmainCRTStartup+…
  rbx 0x7ff7b5c67050     140701883330640        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x67c090           6799504                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x67c020           6799392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7b5c61550
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b5c610c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7b5c6154c` and is now `0x7ff7b5c610c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 c6 b5 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+73
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 57 of 70, line 145: `je .main_Lost`

*then the game is over*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61501 <main.main_Next+11>:    je     0x7ff7b5c61529 <main.main_Lost>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61503     <main.main_Compare>
  rbx 0x26               38                     r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x77c090           7848080                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77c020           7847968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd929c0e    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000077d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b5c61501` and is now `0x7ff7b5c61503`. The instruction is 2 bytes long (`74 26`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 70, line 147: `lea rcx, [Text_Low]`

*expect that it is too low*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61503 <main.main_Compare>:    lea    rcx,[rip+0x1b3e]        # 0x7ff7b5c63048 <Text_Low>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c6150a     <main.main_Compare+…
  rbx 0x26               38                     r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff7b5c63048     140701883314248        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x77c090           7848080                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77c020           7847968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd929c0e    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000077d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b5c63048` goes into `rcx`. This is the address of `Text_Low`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff7b5c63048`. `rip` was `0x7ff7b5c61503` and is now `0x7ff7b5c6150a`. The instruction is 7 bytes long (`48 8d 0d 3e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 70, line 148: `cmp [Guess], ebx`

*compare with the secret number*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6150a <main.main_Compare+7>:    cmp    DWORD PTR [rip+0x5b20],ebx        # 0x7ff7b5c67030 <Guess>
(gdb) x/4xb 0x7ff7b5c67030
0x7ff7b5c67030 <Guess>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61510     <main.main_Compare+…
  rbx 0x26               38                     r9  0x0                0                    * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b5c63048     140701883314248        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x77c090           7848080                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77c020           7847968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd929c0e    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000077d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
(gdb) x/4xb 0x7ff7b5c67030
0x7ff7b5c67030 <Guess>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7b5c67030`. `cmp` compares the memory at `[Guess]`, which holds `0`, with `ebx`, which holds 38 (in hex `0x26`). Secretly it subtracts: 0 − 38 = -38. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b5c6150a` and is now `0x7ff7b5c61510`. The instruction is 6 bytes long (`39 1d 20 5b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b5c67030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 60 of 70, line 149: `je .main_Won`

*branch if both are equal*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61510 <main.main_Compare+13>:    je     0x7ff7b5c61534 <main.main_Won>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61512     <main.main_Compare+…
  rbx 0x26               38                     r9  0x0                0                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b5c63048     140701883314248        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x77c090           7848080                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77c020           7847968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd929c0e    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000077d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b5c61510` and is now `0x7ff7b5c61512`. The instruction is 2 bytes long (`74 22`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 70, line 150: `jl .main_Hint`

*branch if it is less*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61512 <main.main_Compare+15>:    jl     0x7ff7b5c6151b <main.main_Hint>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c6151b     <main.main_Hint>
  rbx 0x26               38                     r9  0x0                0                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b5c63048     140701883314248        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x77c090           7848080                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77c020           7847968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd929c0e    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000077d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Hint`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7b5c61512` and is now `0x7ff7b5c6151b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 70, line 153: `call printf`

*show the hint*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6151b <main.main_Hint>:    call   0x7ff7b5c626f0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61520     <main.main_Hint+5>
  rbx 0x26               38                   * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x779a58           7838296                cs     0x33               51
  rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x77c090           7848080                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77c020           7847968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd929c0e    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x9`. `rcx` was `0x7ff7b5c63048` and is now `0x5ffda0`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x779a58`. `r11` was `0x246` and is now `0x5ffca0`. `rip` was `0x7ff7b5c6151b` and is now `0x7ff7b5c61520`. The instruction is 5 bytes long (`e8 d0 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 70, line 154: `inc r12d`

*go to the next try*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61520 <main.main_Hint+5>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61523     <main.main_Hint+8>
  rbx 0x26               38                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x779a58           7838296                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x77c090           7848080                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77c020           7847968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd929c0e    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** `r12d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x7ff7b5c61520` and is now `0x7ff7b5c61523`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 70, line 155: `cmp r12d, TRIES`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61523 <main.main_Hint+8>:    cmp    r12d,0x7
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61527     <main.main_Hint+12>
  rbx 0x26               38                     r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x779a58           7838296                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x77c090           7848080                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77c020           7847968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd929c0e    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** `cmp` compares `r12d`, which holds `2`, with the number `7`. Secretly it subtracts: 2 − 7 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b5c61523` and is now `0x7ff7b5c61527`. The instruction is 4 bytes long (`41 83 fc 07`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 70, line 156: `jle .main_Next`

*repeat until all are used*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61527 <main.main_Hint+12>:    jle    0x7ff7b5c614f6 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c614f6     <main.main_Next>
  rbx 0x26               38                     r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x779a58           7838296                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x77c090           7848080                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77c020           7847968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd929c0e    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b5c61527` and is now `0x7ff7b5c614f6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. We only come there if we turn the jumps before it, too. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+73
(gdb) continue
(gdb) set $eflags ^= 0x40
(gdb) tbreak *main+88
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 66 of 70, line 149: `je .main_Won`

*branch if both are equal*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61510 <main.main_Compare+13>:    je     0x7ff7b5c61534 <main.main_Won>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61534     <main.main_Won>
  rbx 0x26               38                     r9  0x0                0                      eflags 0x2d3              [ CF AF ZF SF IF ]
  rcx 0x7ff7b5c63048     140701883314248        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7fc090           8372368                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fc020           8372256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd9cbef9    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x00000000007fd2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Won`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7b5c61510` and is now `0x7ff7b5c61534`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=1` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 70, line 162: `lea rcx, [Text_Won]`

*load address of the good line*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61534 <main.main_Won>:    lea    rcx,[rip+0x1b22]        # 0x7ff7b5c6305d <Text_Won>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c6153b     <main.main_Won+7>
  rbx 0x26               38                     r9  0x0                0                      eflags 0x2d3              [ CF AF ZF SF IF ]
* rcx 0x7ff7b5c6305d     140701883314269        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7fc090           8372368                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fc020           8372256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd9cbef9    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x00000000007fd2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b5c6305d` goes into `rcx`. This is the address of `Text_Won`.
- **Registers:**  `rcx` was `0x7ff7b5c63048` and is now `0x7ff7b5c6305d`. `rip` was `0x7ff7b5c61534` and is now `0x7ff7b5c6153b`. The instruction is 7 bytes long (`48 8d 0d 22 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=1` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 70, line 163: `mov edx, r12d`

*load the number of tries*

```text
(gdb) x/i $rip
=> 0x7ff7b5c6153b <main.main_Won+7>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c6153e     <main.main_Show>
  rbx 0x26               38                     r9  0x0                0                      eflags 0x2d3              [ CF AF ZF SF IF ]
  rcx 0x7ff7b5c6305d     140701883314269        r10 0x0                0                      cs     0x33               51
* rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7fc090           8372368                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fc020           8372256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfd9cbef9    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x00000000007fd2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7b5c6153b` and is now `0x7ff7b5c6153e`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=1` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. We only come there if we turn the jumps before it, too. Then turn `SF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+73
(gdb) continue
(gdb) set $eflags ^= 0x40
(gdb) tbreak *main+90
(gdb) continue
(gdb) set $eflags ^= 0x80
```

#### Step 69 of 70, line 150: `jl .main_Hint`

*branch if it is less*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61512 <main.main_Compare+15>:    jl     0x7ff7b5c6151b <main.main_Hint>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c61514     <main.main_Compare+…
  rbx 0x26               38                     r9  0x0                0                      eflags 0x213              [ CF AF IF ]
  rcx 0x7ff7b5c63048     140701883314248        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x65c090           6668432                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65c020           6668320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfda5b882    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000065d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b5c61512` and is now `0x7ff7b5c61514`. The instruction is 2 bytes long (`7c 07`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 70, line 151: `lea rcx, [Text_High]`

*it is too high*

```text
(gdb) x/i $rip
=> 0x7ff7b5c61514 <main.main_Compare+17>:    lea    rcx,[rip+0x1b37]        # 0x7ff7b5c63052 <Text_High>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b5c6151b     <main.main_Hint>
  rbx 0x26               38                     r9  0x0                0                      eflags 0x213              [ CF AF IF ]
* rcx 0x7ff7b5c63052     140701883314258        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x65c090           6668432                es     0x2b               43
  rbp 0x7ff7b5c67058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65c020           6668320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x01dd964bfda5b882    0x0000000000000064
0x5ffe60:    0x0000000000000007    0x000000000065d2c8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b5c67050    0x00007ff7b5c610c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b5c63052` goes into `rcx`. This is the address of `Text_High`.
- **Registers:**  `rcx` was `0x7ff7b5c63048` and is now `0x7ff7b5c63052`. `rip` was `0x7ff7b5c61514` and is now `0x7ff7b5c6151b`. The instruction is 7 bytes long (`48 8d 0d 37 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `dice.asm`: the source code

```nasm
;
; FILE: dice.asm
;
; DESCRIPTION:
; Throws a die ten times.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

SIDES                         equ 6                             ; sides of the die

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Seed:
  dd        1                                                   ; where the row of numbers begins
Text:
  db        "%d ", 0                                            ; one throw
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a number that looks like chance.
;
; @details The next number is calculated from the last one.
;
; @param   ecx  how many different numbers
; @retval  eax  a number from 0 to that count minus 1
;
Random:
.Random_Next:
  mov       ecx, ecx                                            ; keep the count
  imul      eax, [Seed], 1103515245                             ; mix the bits
  add       eax, 12345                                          ; and move them
  mov       [Seed], eax                                         ; keep it for the next time
.Random_Cut:
  shr       eax, 16                                             ; the upper bits are better mixed
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; edx is the remainder
  mov       eax, edx                                            ; give it back
  ret                                                           ; return to caller

;
; @brief   Shows ten throws.
;
; @details The row is the same each time, because the seed is the same.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 10                                             ; ten throws
.main_Next:
  mov       ecx, SIDES                                          ; load the number of sides
  call      Random                                              ; throw the die
  inc       eax                                                 ; from 1 to 6, not from 0 to 5
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the throw
  call      printf                                              ; show it
  dec       ebx                                                 ; one throw less
  jnz       .main_Next                                          ; repeat for all throws
  lea       rcx, [Text_End]                                     ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                       | **What it does**                                             |
| -------- | ------------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`                  | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                  | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `SIDES equ 6`                  | It gives a number a name: `SIDES` means `6` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Seed:`                        | A name for the memory that follows. In the code, `Seed` is the address of its first byte, and `[Seed]` is what lies there. |
| 26       | `dd 1`                         | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                        | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "%d ", 0`                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 29       | `Text_End:`                    | A name for the memory that follows. In the code, `Text_End` is the address of its first byte, and `[Text_End]` is what lies there. |
| 30       | `db 10, 0`                     | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 36       | `section .text`                | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 46       | `Random:`                      | The function `Random` begins here. What it does: Gives a number that looks like chance. |
| 47       | `.Random_Next:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Random_Next`. |
| 48       | `mov ecx, ecx`                 | It copies the number in `ecx` into `ecx`. `ecx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 49       | `imul eax, [Seed], 1103515245` | It multiplies the number in memory at the place that is called `Seed` by 1103515245 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 50       | `add eax, 12345`               | It adds the number 12345 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 51       | `mov [Seed], eax`              | It copies the number in `eax` into the memory at the place that is called `Seed` (4 bytes). The old number there is gone. No flag changes. |
| 52       | `.Random_Cut:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Random_Cut`. |
| 53       | `shr eax, 16`                  | It moves all bits of `eax` 16 places to the right. Zeros come in at the left. That is the same as dividing by 65536, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 54       | `xor edx, edx`                 | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 55       | `div ecx`                      | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 56       | `mov eax, edx`                 | It copies the number in `edx` into `eax`. `edx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 57       | `ret`                          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 67       | `main:`                        | The function `main` begins here. What it does: Shows ten throws. |
| 68       | `.main_Push_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 69       | `push rbx`                     | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 70       | `sub rsp, 32`                  | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 71       | `mov ebx, 10`                  | It puts the number 10 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 72       | `.main_Next:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 73       | `mov ecx, SIDES`               | It puts the number `SIDES` (that is 6) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 74       | `call Random`                  | It calls the function `Random`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Random`. When `Random` is done, its `ret` comes back to the next line. What `Random` does: Gives a number that looks like chance. |
| 75       | `inc eax`                      | It adds 1 to `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 76       | `lea rcx, [Text]`              | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `mov edx, eax`                 | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 78       | `call printf`                  | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 79       | `dec ebx`                      | It subtracts 1 from `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 80       | `jnz .main_Next`               | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 81       | `lea rcx, [Text_End]`          | It works out the address of `Text_End` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `call printf`                  | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 83       | `.main_Pop_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 84       | `xor eax, eax`                 | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 85       | `add rsp, 32`                  | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 86       | `pop rbx`                      | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 87       | `ret`                          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `dice` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK043
PS> nasm -f win64 dice.asm
PS> gcc dice.obj -o dice.exe
PS> gdb -q .\dice.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff736721471 in main ()
(gdb) x/i $rip
=> 0x7ff736721471 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 43 dice
```

#### Step 1 of 179, line 69: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff736721471 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff736727170     140699747119472        r8  0x727190           7500176              * rip    0x7ff736721472     <main+1>
  rbx 0x7ff736727040     140699747119168        r9  0x723618           7484952                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7367214b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff736727040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff736721471` and is now `0x7ff736721472`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 72 36 f7 7f 00 00`. As a number that is `0x7ff736727040`.

#### Step 2 of 179, line 70: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff736721472 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff736727170     140699747119472        r8  0x727190           7500176              * rip    0x7ff736721476     <main+5>
  rbx 0x7ff736727040     140699747119168        r9  0x723618           7484952                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff736727040
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff736721472` and is now `0x7ff736721476`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 179, line 71: `mov ebx, 10`

*ten throws*

```text
(gdb) x/i $rip
=> 0x7ff736721476 <main+5>:    mov    ebx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ff736727170     140699747119472        r8  0x727190           7500176              * rip    0x7ff73672147b     <main.main_Next>
* rbx 0xa                10                     r9  0x723618           7484952                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff736727040
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0x36727040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff736727040` and is now `0xa`. `rip` was `0x7ff736721476` and is now `0x7ff73672147b`. The instruction is 5 bytes long (`bb 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 179, line 73: `mov ecx, SIDES`

*load the number of sides*

```text
(gdb) x/i $rip
=> 0x7ff73672147b <main.main_Next>:    mov    ecx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7ff736727170     140699747119472        r8  0x727190           7500176              * rip    0x7ff736721480     <main.main_Next+5>
  rbx 0xa                10                     r9  0x723618           7484952                eflags 0x206              [ PF IF ]
* rcx 0x6                6                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff736727040
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It puts the number `6` into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x6`. `rip` was `0x7ff73672147b` and is now `0x7ff736721480`. The instruction is 5 bytes long (`b9 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 179, line 74: `call Random`

*throw the die*

```text
(gdb) x/i $rip
=> 0x7ff736721480 <main.main_Next+5>:    call   0x7ff736721450 <Random.Random_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff736727170     140699747119472        r8  0x727190           7500176              * rip    0x7ff736721450     <Random.Random_Next>
  rbx 0xa                10                     r9  0x723618           7484952                eflags 0x206              [ PF IF ]
  rcx 0x6                6                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff736727040    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff736721485`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Random`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff736721480` and is now `0x7ff736721450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `85 14 72 36 f7 7f 00 00`. As a number that is `0x7ff736721485`.

#### Step 6 of 179, line 48: `mov ecx, ecx`

*keep the count*

```text
(gdb) x/i $rip
=> 0x7ff736721450 <Random.Random_Next>:    mov    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff736727170     140699747119472        r8  0x727190           7500176              * rip    0x7ff736721452     <Random.Random_Next…
  rbx 0xa                10                     r9  0x723618           7484952                eflags 0x206              [ PF IF ]
  rcx 0x6                6                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff736727040    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ecx`. The number is `6`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff736721450` and is now `0x7ff736721452`. The instruction is 2 bytes long (`89 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 179, line 49: `imul eax, [Seed], 1103515245`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x7ff736721452 <Random.Random_Next+2>:    imul   eax,DWORD PTR [rip+0x1ba4],0x41c64e6d        # 0x7ff736723000 <__data_start__>
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x41c64e6d         1103515245             r8  0x727190           7500176              * rip    0x7ff73672145c     <Random.Random_Next…
  rbx 0xa                10                     r9  0x723618           7484952              * eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff736727040    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x01    0x00    0x00    0x00
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff736723000`. That is the place that we call `Seed`. It multiplies with a sign: 1 × 0x41c64e6d = 0x41c64e6d. The result goes into `eax`.
- **Registers:**  `rax` was `0x7ff736727170` and is now `0x41c64e6d`. `rip` was `0x7ff736721452` and is now `0x7ff73672145c`. The instruction is 10 bytes long (`69 05 a4 1b 00 00 6d 4e c6 41`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff736723000` (`Seed`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 8 of 179, line 50: `add eax, 12345`

*and move them*

```text
(gdb) x/i $rip
=> 0x7ff73672145c <Random.Random_Next+12>:    add    eax,0x3039
(gdb) stepi
(gdb) info registers
* rax 0x41c67ea6         1103527590             r8  0x727190           7500176              * rip    0x7ff736721461     <Random.Random_Next…
  rbx 0xa                10                     r9  0x723618           7484952              * eflags 0x216              [ PF AF IF ]
  rcx 0x6                6                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff736727040    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `eax` held `0x41c64e6d`. The processor calculates 0x41c64e6d + 12345 = 0x41c67ea6 and puts the result into `eax`.
- **Registers:**  `rax` was `0x41c64e6d` and is now `0x41c67ea6`. `rip` was `0x7ff73672145c` and is now `0x7ff736721461`. The instruction is 5 bytes long (`05 39 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 179, line 51: `mov [Seed], eax`

*keep it for the next time*

```text
(gdb) x/i $rip
=> 0x7ff736721461 <Random.Random_Next+17>:    mov    DWORD PTR [rip+0x1b99],eax        # 0x7ff736723000 <__data_start__>
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41c67ea6         1103527590             r8  0x727190           7500176              * rip    0x7ff736721467     <Random.Random_Cut>
  rbx 0xa                10                     r9  0x723618           7484952                eflags 0x216              [ PF AF IF ]
  rcx 0x6                6                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff736727040    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff736723000`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is `0x41c67ea6`. Before, the memory at `[Seed]` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff736721461` and is now `0x7ff736721467`. The instruction is 6 bytes long (`89 05 99 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff736723000` (`Seed`) were `01 00 00 00` and are now `a6 7e c6 41`. The lowest byte stands first. As a number that is `0x41c67ea6`.

#### Step 10 of 179, line 53: `shr eax, 16`

*the upper bits are better mixed*

```text
(gdb) x/i $rip
=> 0x7ff736721467 <Random.Random_Cut>:    shr    eax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x41c6             16838                  r8  0x727190           7500176              * rip    0x7ff73672146a     <Random.Random_Cut+…
  rbx 0xa                10                     r9  0x723618           7484952              * eflags 0x206              [ PF IF ]
  rcx 0x6                6                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff736727040    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It moves all bits of `eax` 16 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0100 0001 1100 0110 0111 1110 1010 0110 before = 0x41c67ea60000 0000 0000 0000 0100 0001 1100 0110 after = 16838`
- **Registers:**  `rax` was `0x41c67ea6` and is now `0x41c6`. `rip` was `0x7ff736721467` and is now `0x7ff73672146a`. The instruction is 3 bytes long (`c1 e8 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 179, line 54: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff73672146a <Random.Random_Cut+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x41c6             16838                  r8  0x727190           7500176              * rip    0x7ff73672146c     <Random.Random_Cut+…
  rbx 0xa                10                     r9  0x723618           7484952              * eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x220b506520a6     37431988789414         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff736727040    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 7450512 (in hex `0x71af90`).
- **Registers:**  `rdx` was `0x71af90` and is now `0x0`. `rip` was `0x7ff73672146a` and is now `0x7ff73672146c`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 179, line 55: `div ecx`

*edx is the remainder*

```text
(gdb) x/i $rip
=> 0x7ff73672146c <Random.Random_Cut+5>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0xaf6              2806                   r8  0x727190           7500176              * rip    0x7ff73672146e     <Random.Random_Cut+…
  rbx 0xa                10                     r9  0x723618           7484952                eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x220b506520a6     37431988789414         cs     0x33               51
* rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff736727040    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 16838. It is divided by `ecx`, which is 6. Division gives two results: 16838 : 6 = 2806, remainder 2. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x41c6` and is now `0xaf6`. `rdx` was `0x0` and is now `0x2`. `rip` was `0x7ff73672146c` and is now `0x7ff73672146e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 179, line 56: `mov eax, edx`

*give it back*

```text
(gdb) x/i $rip
=> 0x7ff73672146e <Random.Random_Cut+7>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x727190           7500176              * rip    0x7ff736721470     <Random.Random_Cut+…
  rbx 0xa                10                     r9  0x723618           7484952                eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff736727040    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is `2`. Before, `eax` held 2806 (in hex `0xaf6`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xaf6` and is now `0x2`. `rip` was `0x7ff73672146e` and is now `0x7ff736721470`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 179, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff736721470 <Random.Random_Cut+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x727190           7500176              * rip    0x7ff736721485     <main.main_Next+10>
  rbx 0xa                10                     r9  0x723618           7484952                eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff736727040
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff736721485`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff736721470` and is now `0x7ff736721485`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `85 14 72 36 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 15 of 179, line 75: `inc eax`

*from 1 to 6, not from 0 to 5*

```text
(gdb) x/i $rip
=> 0x7ff736721485 <main.main_Next+10>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r8  0x727190           7500176              * rip    0x7ff736721487     <main.main_Next+12>
  rbx 0xa                10                     r9  0x723618           7484952              * eflags 0x206              [ PF IF ]
  rcx 0x6                6                      r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff736727040
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `eax` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rax` was `0x2` and is now `0x3`. `rip` was `0x7ff736721485` and is now `0x7ff736721487`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 179, line 76: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff736721487 <main.main_Next+12>:    lea    rcx,[rip+0x1b76]        # 0x7ff736723004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x727190           7500176              * rip    0x7ff73672148e     <main.main_Next+19>
  rbx 0xa                10                     r9  0x723618           7484952                eflags 0x206              [ PF IF ]
* rcx 0x7ff736723004     140699747102724        r10 0x220b506520a6     37431988789414         cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff736727040
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff736723004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x6` and is now `0x7ff736723004`. `rip` was `0x7ff736721487` and is now `0x7ff73672148e`. The instruction is 7 bytes long (`48 8d 0d 76 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 179, line 77: `mov edx, eax`

*load the throw*

```text
(gdb) x/i $rip
=> 0x7ff73672148e <main.main_Next+19>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x727190           7500176              * rip    0x7ff736721490     <main.main_Next+21>
  rbx 0xa                10                     r9  0x723618           7484952                eflags 0x206              [ PF IF ]
  rcx 0x7ff736723004     140699747102724        r10 0x220b506520a6     37431988789414         cs     0x33               51
* rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff736727040
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `3`. Before, `edx` held `2`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x2` and is now `0x3`. `rip` was `0x7ff73672148e` and is now `0x7ff736721490`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 179, line 78: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff736721490 <main.main_Next+21>:    call   0x7ff736722600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x2                2                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721495     <main.main_Next+26>
  rbx 0xa                10                   * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000727190    0x0000000000723618
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `2`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x2`. `rcx` was `0x7ff736723004` and is now `0x5ffdb0`. `rdx` was `0x3` and is now `0x10000`. `r8` was `0x727190` and is now `0x7ffffffffffffffc`. `r9` was `0x723618` and is now `0x2042`. `r10` was `0x220b506520a6` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff736721490` and is now `0x7ff736721495`. The instruction is 5 bytes long (`e8 6b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 179, line 79: `dec ebx`

*one throw less*

```text
(gdb) x/i $rip
=> 0x7ff736721495 <main.main_Next+26>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721497     <main.main_Next+28>
* rbx 0x9                9                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000727190    0x0000000000723618
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `ebx` held 10 (in hex `0xa`). `dec` subtracts 1, and now it holds `9`.
- **Registers:**  `rbx` was `0xa` and is now `0x9`. `rip` was `0x7ff736721495` and is now `0x7ff736721497`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 179, line 80: `jnz .main_Next`

*repeat for all throws*

```text
(gdb) x/i $rip
=> 0x7ff736721497 <main.main_Next+28>:    jne    0x7ff73672147b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672147b     <main.main_Next>
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000727190    0x0000000000723618
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff736721497` and is now `0x7ff73672147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 179, line 73: `mov ecx, SIDES`

*load the number of sides*

```text
(gdb) x/i $rip
=> 0x7ff73672147b <main.main_Next>:    mov    ecx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721480     <main.main_Next+5>
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x6                6                      r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000727190    0x0000000000723618
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It puts the number `6` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x6`. `rip` was `0x7ff73672147b` and is now `0x7ff736721480`. The instruction is 5 bytes long (`b9 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 179, line 74: `call Random`

*throw the die*

```text
(gdb) x/i $rip
=> 0x7ff736721480 <main.main_Next+5>:    call   0x7ff736721450 <Random.Random_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721450     <Random.Random_Next>
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x6                6                      r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000003    0x0000000000727190
0x5ffe78:    0x0000000000723618    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff736721485`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Random`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff736721480` and is now `0x7ff736721450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `85 14 72 36 f7 7f 00 00`. As a number that is `0x7ff736721485`.

#### Step 23 of 179, line 48: `mov ecx, ecx`

*keep the count*

```text
(gdb) x/i $rip
=> 0x7ff736721450 <Random.Random_Next>:    mov    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721452     <Random.Random_Next…
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x6                6                      r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000003    0x0000000000727190
0x5ffe78:    0x0000000000723618    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ecx`. The number is `6`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff736721450` and is now `0x7ff736721452`. The instruction is 2 bytes long (`89 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 179, line 49: `imul eax, [Seed], 1103515245`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x7ff736721452 <Random.Random_Next+2>:    imul   eax,DWORD PTR [rip+0x1ba4],0x41c64e6d        # 0x7ff736723000 <__data_start__>
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41
(gdb) stepi
(gdb) info registers
* rax 0x967e80ae         2524872878             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672145c     <Random.Random_Next…
  rbx 0x9                9                      r9  0x2042             8258                 * eflags 0xa83              [ CF SF IF OF ]
  rcx 0x6                6                      r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000003    0x0000000000727190
0x5ffe78:    0x0000000000723618    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff736723000`. That is the place that we call `Seed`. It multiplies with a sign: 0x41c67ea6 × 0x41c64e6d = 0x967e80ae. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x967e80ae`. `rip` was `0x7ff736721452` and is now `0x7ff73672145c`. The instruction is 10 bytes long (`69 05 a4 1b 00 00 6d 4e c6 41`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the result did not fit. The other flags have no meaning after `imul`. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x7ff736723000` (`Seed`): `a6 7e c6 41`. The lowest byte stands first. Reading does not change them. As a number that is `0x41c67ea6`.

#### Step 25 of 179, line 50: `add eax, 12345`

*and move them*

```text
(gdb) x/i $rip
=> 0x7ff73672145c <Random.Random_Next+12>:    add    eax,0x3039
(gdb) stepi
(gdb) info registers
* rax 0x967eb0e7         2524885223             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721461     <Random.Random_Next…
  rbx 0x9                9                      r9  0x2042             8258                 * eflags 0x296              [ PF AF SF IF ]
  rcx 0x6                6                      r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000003    0x0000000000727190
0x5ffe78:    0x0000000000723618    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `eax` held `0x967e80ae`. The processor calculates 0x967e80ae + 12345 = 0x967eb0e7 and puts the result into `eax`.
- **Registers:**  `rax` was `0x967e80ae` and is now `0x967eb0e7`. `rip` was `0x7ff73672145c` and is now `0x7ff736721461`. The instruction is 5 bytes long (`05 39 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 26 of 179, line 51: `mov [Seed], eax`

*keep it for the next time*

```text
(gdb) x/i $rip
=> 0x7ff736721461 <Random.Random_Next+17>:    mov    DWORD PTR [rip+0x1b99],eax        # 0x7ff736723000 <__data_start__>
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xa6    0x7e    0xc6    0x41
(gdb) stepi
(gdb) info registers
  rax 0x967eb0e7         2524885223             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721467     <Random.Random_Cut>
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x296              [ PF AF SF IF ]
  rcx 0x6                6                      r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000003    0x0000000000727190
0x5ffe78:    0x0000000000723618    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff736723000`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is `0x967eb0e7`. Before, the memory at `[Seed]` held `0x41c67ea6`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff736721461` and is now `0x7ff736721467`. The instruction is 6 bytes long (`89 05 99 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff736723000` (`Seed`) were `a6 7e c6 41` and are now `e7 b0 7e 96`. The lowest byte stands first. As a number that is `0x967eb0e7`.

#### Step 27 of 179, line 53: `shr eax, 16`

*the upper bits are better mixed*

```text
(gdb) x/i $rip
=> 0x7ff736721467 <Random.Random_Cut>:    shr    eax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x967e             38526                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672146a     <Random.Random_Cut+…
  rbx 0x9                9                      r9  0x2042             8258                 * eflags 0xa07              [ CF PF IF OF ]
  rcx 0x6                6                      r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000003    0x0000000000727190
0x5ffe78:    0x0000000000723618    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It moves all bits of `eax` 16 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1001 0110 0111 1110 1011 0000 1110 0111 before = 0x967eb0e70000 0000 0000 0000 1001 0110 0111 1110 after = 38526`
- **Registers:**  `rax` was `0x967eb0e7` and is now `0x967e`. `rip` was `0x7ff736721467` and is now `0x7ff73672146a`. The instruction is 3 bytes long (`c1 e8 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 28 of 179, line 54: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff73672146a <Random.Random_Cut+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x967e             38526                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672146c     <Random.Random_Cut+…
  rbx 0x9                9                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000003    0x0000000000727190
0x5ffe78:    0x0000000000723618    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 65536 (in hex `0x10000`).
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff73672146a` and is now `0x7ff73672146c`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. It was 1 before. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 29 of 179, line 55: `div ecx`

*edx is the remainder*

```text
(gdb) x/i $rip
=> 0x7ff73672146c <Random.Random_Cut+5>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x1915             6421                   r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672146e     <Random.Random_Cut+…
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000003    0x0000000000727190
0x5ffe78:    0x0000000000723618    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 38526. It is divided by `ecx`, which is 6. Division gives two results: 38526 : 6 = 6421, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x967e` and is now `0x1915`. `rip` was `0x7ff73672146c` and is now `0x7ff73672146e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 179, line 56: `mov eax, edx`

*give it back*

```text
(gdb) x/i $rip
=> 0x7ff73672146e <Random.Random_Cut+7>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721470     <Random.Random_Cut+…
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000003    0x0000000000727190
0x5ffe78:    0x0000000000723618    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is `0`. Before, `eax` held 6421 (in hex `0x1915`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1915` and is now `0x0`. `rip` was `0x7ff73672146e` and is now `0x7ff736721470`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 179, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff736721470 <Random.Random_Cut+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721485     <main.main_Next+10>
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000727190    0x0000000000723618
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff736721485`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff736721470` and is now `0x7ff736721485`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `85 14 72 36 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 32 of 179, line 75: `inc eax`

*from 1 to 6, not from 0 to 5*

```text
(gdb) x/i $rip
=> 0x7ff736721485 <main.main_Next+10>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721487     <main.main_Next+12>
  rbx 0x9                9                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000727190    0x0000000000723618
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `eax` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff736721485` and is now `0x7ff736721487`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 179, line 76: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff736721487 <main.main_Next+12>:    lea    rcx,[rip+0x1b76]        # 0x7ff736723004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672148e     <main.main_Next+19>
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff736723004     140699747102724        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000727190    0x0000000000723618
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff736723004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x6` and is now `0x7ff736723004`. `rip` was `0x7ff736721487` and is now `0x7ff73672148e`. The instruction is 7 bytes long (`48 8d 0d 76 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 179, line 77: `mov edx, eax`

*load the throw*

```text
(gdb) x/i $rip
=> 0x7ff73672148e <main.main_Next+19>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721490     <main.main_Next+21>
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff736723004     140699747102724        r10 0x1                1                      cs     0x33               51
* rdx 0x1                1                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000727190    0x0000000000723618
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff73672148e` and is now `0x7ff736721490`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 179, line 78: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff736721490 <main.main_Next+21>:    call   0x7ff736722600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721495     <main.main_Next+26>
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `2`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x2`. `rcx` was `0x7ff736723004` and is now `0x5ffdb0`. `rdx` was `0x1` and is now `0x10000`. `r10` was `0x1` and is now `0x5ffa7f`. `rip` was `0x7ff736721490` and is now `0x7ff736721495`. The instruction is 5 bytes long (`e8 6b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 179, line 79: `dec ebx`

*one throw less*

```text
(gdb) x/i $rip
=> 0x7ff736721495 <main.main_Next+26>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721497     <main.main_Next+28>
* rbx 0x8                8                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `ebx` held `9`. `dec` subtracts 1, and now it holds `8`.
- **Registers:**  `rbx` was `0x9` and is now `0x8`. `rip` was `0x7ff736721495` and is now `0x7ff736721497`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 179, line 80: `jnz .main_Next`

*repeat for all throws*

```text
(gdb) x/i $rip
=> 0x7ff736721497 <main.main_Next+28>:    jne    0x7ff73672147b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672147b     <main.main_Next>
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff736721497` and is now `0x7ff73672147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 179, line 73: `mov ecx, SIDES`

*load the number of sides*

```text
(gdb) x/i $rip
=> 0x7ff73672147b <main.main_Next>:    mov    ecx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721480     <main.main_Next+5>
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It puts the number `6` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x6`. `rip` was `0x7ff73672147b` and is now `0x7ff736721480`. The instruction is 5 bytes long (`b9 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 179, line 74: `call Random`

*throw the die*

```text
(gdb) x/i $rip
=> 0x7ff736721480 <main.main_Next+5>:    call   0x7ff736721450 <Random.Random_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721450     <Random.Random_Next>
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000001    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff736721485`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Random`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff736721480` and is now `0x7ff736721450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `85 14 72 36 f7 7f 00 00`. As a number that is `0x7ff736721485`.

#### Step 40 of 179, line 48: `mov ecx, ecx`

*keep the count*

```text
(gdb) x/i $rip
=> 0x7ff736721450 <Random.Random_Next>:    mov    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721452     <Random.Random_Next…
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000001    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ecx`. The number is `6`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff736721450` and is now `0x7ff736721452`. The instruction is 2 bytes long (`89 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 179, line 49: `imul eax, [Seed], 1103515245`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x7ff736721452 <Random.Random_Next+2>:    imul   eax,DWORD PTR [rip+0x1ba4],0x41c64e6d        # 0x7ff736723000 <__data_start__>
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96
(gdb) stepi
(gdb) info registers
* rax 0x2781b45b         662811739              r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672145c     <Random.Random_Next…
  rbx 0x8                8                      r9  0x2042             8258                 * eflags 0xa03              [ CF IF OF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000001    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff736723000`. That is the place that we call `Seed`. It multiplies with a sign: 0x967eb0e7 × 0x41c64e6d = 662811739. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x2781b45b`. `rip` was `0x7ff736721452` and is now `0x7ff73672145c`. The instruction is 10 bytes long (`69 05 a4 1b 00 00 6d 4e c6 41`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the result did not fit. The other flags have no meaning after `imul`. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x7ff736723000` (`Seed`): `e7 b0 7e 96`. The lowest byte stands first. Reading does not change them. As a number that is `0x967eb0e7`.

#### Step 42 of 179, line 50: `add eax, 12345`

*and move them*

```text
(gdb) x/i $rip
=> 0x7ff73672145c <Random.Random_Next+12>:    add    eax,0x3039
(gdb) stepi
(gdb) info registers
* rax 0x2781e494         662824084              r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721461     <Random.Random_Next…
  rbx 0x8                8                      r9  0x2042             8258                 * eflags 0x212              [ AF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000001    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `eax` held 662811739 (in hex `0x2781b45b`). The processor calculates 662811739 + 12345 = 662824084 and puts the result into `eax`.
- **Registers:**  `rax` was `0x2781b45b` and is now `0x2781e494`. `rip` was `0x7ff73672145c` and is now `0x7ff736721461`. The instruction is 5 bytes long (`05 39 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 43 of 179, line 51: `mov [Seed], eax`

*keep it for the next time*

```text
(gdb) x/i $rip
=> 0x7ff736721461 <Random.Random_Next+17>:    mov    DWORD PTR [rip+0x1b99],eax        # 0x7ff736723000 <__data_start__>
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0xe7    0xb0    0x7e    0x96
(gdb) stepi
(gdb) info registers
  rax 0x2781e494         662824084              r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721467     <Random.Random_Cut>
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x212              [ AF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000001    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff736723000`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is 662824084 (in hex `0x2781e494`). Before, the memory at `[Seed]` held `0x967eb0e7`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff736721461` and is now `0x7ff736721467`. The instruction is 6 bytes long (`89 05 99 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff736723000` (`Seed`) were `e7 b0 7e 96` and are now `94 e4 81 27`. The lowest byte stands first. As a number that is 662824084 (in hex `0x2781e494`).

#### Step 44 of 179, line 53: `shr eax, 16`

*the upper bits are better mixed*

```text
(gdb) x/i $rip
=> 0x7ff736721467 <Random.Random_Cut>:    shr    eax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x2781             10113                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672146a     <Random.Random_Cut+…
  rbx 0x8                8                      r9  0x2042             8258                 * eflags 0x207              [ CF PF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000001    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It moves all bits of `eax` 16 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0010 0111 1000 0001 1110 0100 1001 0100 before = 6628240840000 0000 0000 0000 0010 0111 1000 0001 after = 10113`
- **Registers:**  `rax` was `0x2781e494` and is now `0x2781`. `rip` was `0x7ff736721467` and is now `0x7ff73672146a`. The instruction is 3 bytes long (`c1 e8 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 179, line 54: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff73672146a <Random.Random_Cut+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x2781             10113                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672146c     <Random.Random_Cut+…
  rbx 0x8                8                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000001    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 65536 (in hex `0x10000`).
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff73672146a` and is now `0x7ff73672146c`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 179, line 55: `div ecx`

*edx is the remainder*

```text
(gdb) x/i $rip
=> 0x7ff73672146c <Random.Random_Cut+5>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x695              1685                   r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672146e     <Random.Random_Cut+…
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000001    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 10113. It is divided by `ecx`, which is 6. Division gives two results: 10113 : 6 = 1685, remainder 3. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x2781` and is now `0x695`. `rdx` was `0x0` and is now `0x3`. `rip` was `0x7ff73672146c` and is now `0x7ff73672146e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 179, line 56: `mov eax, edx`

*give it back*

```text
(gdb) x/i $rip
=> 0x7ff73672146e <Random.Random_Cut+7>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721470     <Random.Random_Cut+…
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000001    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is `3`. Before, `eax` held 1685 (in hex `0x695`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x695` and is now `0x3`. `rip` was `0x7ff73672146e` and is now `0x7ff736721470`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 179, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff736721470 <Random.Random_Cut+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721485     <main.main_Next+10>
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff736721485`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff736721470` and is now `0x7ff736721485`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `85 14 72 36 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 49 of 179, line 75: `inc eax`

*from 1 to 6, not from 0 to 5*

```text
(gdb) x/i $rip
=> 0x7ff736721485 <main.main_Next+10>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721487     <main.main_Next+12>
  rbx 0x8                8                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `eax` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rax` was `0x3` and is now `0x4`. `rip` was `0x7ff736721485` and is now `0x7ff736721487`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 179, line 76: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff736721487 <main.main_Next+12>:    lea    rcx,[rip+0x1b76]        # 0x7ff736723004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672148e     <main.main_Next+19>
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff736723004     140699747102724        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff736723004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x6` and is now `0x7ff736723004`. `rip` was `0x7ff736721487` and is now `0x7ff73672148e`. The instruction is 7 bytes long (`48 8d 0d 76 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 179, line 77: `mov edx, eax`

*load the throw*

```text
(gdb) x/i $rip
=> 0x7ff73672148e <main.main_Next+19>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721490     <main.main_Next+21>
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff736723004     140699747102724        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x4                4                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `4`. Before, `edx` held `3`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x3` and is now `0x4`. `rip` was `0x7ff73672148e` and is now `0x7ff736721490`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 179, line 78: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff736721490 <main.main_Next+21>:    call   0x7ff736722600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721495     <main.main_Next+26>
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `2`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x4` and is now `0x2`. `rcx` was `0x7ff736723004` and is now `0x5ffdb0`. `rdx` was `0x4` and is now `0x10000`. `rip` was `0x7ff736721490` and is now `0x7ff736721495`. The instruction is 5 bytes long (`e8 6b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 179, line 79: `dec ebx`

*one throw less*

```text
(gdb) x/i $rip
=> 0x7ff736721495 <main.main_Next+26>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721497     <main.main_Next+28>
* rbx 0x7                7                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `ebx` held `8`. `dec` subtracts 1, and now it holds `7`.
- **Registers:**  `rbx` was `0x8` and is now `0x7`. `rip` was `0x7ff736721495` and is now `0x7ff736721497`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 179, line 80: `jnz .main_Next`

*repeat for all throws*

```text
(gdb) x/i $rip
=> 0x7ff736721497 <main.main_Next+28>:    jne    0x7ff73672147b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672147b     <main.main_Next>
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff736721497` and is now `0x7ff73672147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 179, line 73: `mov ecx, SIDES`

*load the number of sides*

```text
(gdb) x/i $rip
=> 0x7ff73672147b <main.main_Next>:    mov    ecx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721480     <main.main_Next+5>
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It puts the number `6` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x6`. `rip` was `0x7ff73672147b` and is now `0x7ff736721480`. The instruction is 5 bytes long (`b9 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 179, line 74: `call Random`

*throw the die*

```text
(gdb) x/i $rip
=> 0x7ff736721480 <main.main_Next+5>:    call   0x7ff736721450 <Random.Random_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721450     <Random.Random_Next>
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff736721485`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Random`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff736721480` and is now `0x7ff736721450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `85 14 72 36 f7 7f 00 00`. As a number that is `0x7ff736721485`.

#### Step 57 of 179, line 48: `mov ecx, ecx`

*keep the count*

```text
(gdb) x/i $rip
=> 0x7ff736721450 <Random.Random_Next>:    mov    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721452     <Random.Random_Next…
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ecx`. The number is `6`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff736721450` and is now `0x7ff736721452`. The instruction is 2 bytes long (`89 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 179, line 49: `imul eax, [Seed], 1103515245`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x7ff736721452 <Random.Random_Next+2>:    imul   eax,DWORD PTR [rip+0x1ba4],0x41c64e6d        # 0x7ff736723000 <__data_start__>
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27
(gdb) stepi
(gdb) info registers
* rax 0xc46b6b04         3295374084             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672145c     <Random.Random_Next…
  rbx 0x7                7                      r9  0x2042             8258                 * eflags 0xa83              [ CF SF IF OF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff736723000`. That is the place that we call `Seed`. It multiplies with a sign: 662824084 × 0x41c64e6d = -999593212. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0xc46b6b04`. `rip` was `0x7ff736721452` and is now `0x7ff73672145c`. The instruction is 10 bytes long (`69 05 a4 1b 00 00 6d 4e c6 41`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the result did not fit. The other flags have no meaning after `imul`. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x7ff736723000` (`Seed`): `94 e4 81 27`. The lowest byte stands first. Reading does not change them. As a number that is 662824084 (in hex `0x2781e494`).

#### Step 59 of 179, line 50: `add eax, 12345`

*and move them*

```text
(gdb) x/i $rip
=> 0x7ff73672145c <Random.Random_Next+12>:    add    eax,0x3039
(gdb) stepi
(gdb) info registers
* rax 0xc46b9b3d         3295386429             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721461     <Random.Random_Next…
  rbx 0x7                7                      r9  0x2042             8258                 * eflags 0x282              [ SF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `eax` held `0xc46b6b04` (with a sign that is -999593212). The processor calculates -999593212 + 12345 = -999580867 and puts the result into `eax`.
- **Registers:**  `rax` was `0xc46b6b04` and is now `0xc46b9b3d`. `rip` was `0x7ff73672145c` and is now `0x7ff736721461`. The instruction is 5 bytes long (`05 39 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 60 of 179, line 51: `mov [Seed], eax`

*keep it for the next time*

```text
(gdb) x/i $rip
=> 0x7ff736721461 <Random.Random_Next+17>:    mov    DWORD PTR [rip+0x1b99],eax        # 0x7ff736723000 <__data_start__>
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x94    0xe4    0x81    0x27
(gdb) stepi
(gdb) info registers
  rax 0xc46b9b3d         3295386429             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721467     <Random.Random_Cut>
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x282              [ SF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff736723000`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is `0xc46b9b3d` (with a sign that is -999580867). Before, the memory at `[Seed]` held `0x2781e494`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff736721461` and is now `0x7ff736721467`. The instruction is 6 bytes long (`89 05 99 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff736723000` (`Seed`) were `94 e4 81 27` and are now `3d 9b 6b c4`. The lowest byte stands first. As a number that is `0xc46b9b3d` (with a sign that is -999580867).

#### Step 61 of 179, line 53: `shr eax, 16`

*the upper bits are better mixed*

```text
(gdb) x/i $rip
=> 0x7ff736721467 <Random.Random_Cut>:    shr    eax,0x10
(gdb) stepi
(gdb) info registers
* rax 0xc46b             50283                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672146a     <Random.Random_Cut+…
  rbx 0x7                7                      r9  0x2042             8258                 * eflags 0xa03              [ CF IF OF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It moves all bits of `eax` 16 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1100 0100 0110 1011 1001 1011 0011 1101 before = -9995808670000 0000 0000 0000 1100 0100 0110 1011 after = 50283`
- **Registers:**  `rax` was `0xc46b9b3d` and is now `0xc46b`. `rip` was `0x7ff736721467` and is now `0x7ff73672146a`. The instruction is 3 bytes long (`c1 e8 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 62 of 179, line 54: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff73672146a <Random.Random_Cut+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0xc46b             50283                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672146c     <Random.Random_Cut+…
  rbx 0x7                7                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 65536 (in hex `0x10000`).
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff73672146a` and is now `0x7ff73672146c`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. It was 1 before. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 63 of 179, line 55: `div ecx`

*edx is the remainder*

```text
(gdb) x/i $rip
=> 0x7ff73672146c <Random.Random_Cut+5>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x20bc             8380                   r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672146e     <Random.Random_Cut+…
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 50283. It is divided by `ecx`, which is 6. Division gives two results: 50283 : 6 = 8380, remainder 3. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0xc46b` and is now `0x20bc`. `rdx` was `0x0` and is now `0x3`. `rip` was `0x7ff73672146c` and is now `0x7ff73672146e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 179, line 56: `mov eax, edx`

*give it back*

```text
(gdb) x/i $rip
=> 0x7ff73672146e <Random.Random_Cut+7>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721470     <Random.Random_Cut+…
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is `3`. Before, `eax` held 8380 (in hex `0x20bc`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x20bc` and is now `0x3`. `rip` was `0x7ff73672146e` and is now `0x7ff736721470`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 179, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff736721470 <Random.Random_Cut+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721485     <main.main_Next+10>
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff736721485`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff736721470` and is now `0x7ff736721485`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `85 14 72 36 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 66 of 179, line 75: `inc eax`

*from 1 to 6, not from 0 to 5*

```text
(gdb) x/i $rip
=> 0x7ff736721485 <main.main_Next+10>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721487     <main.main_Next+12>
  rbx 0x7                7                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `eax` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rax` was `0x3` and is now `0x4`. `rip` was `0x7ff736721485` and is now `0x7ff736721487`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 179, line 76: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff736721487 <main.main_Next+12>:    lea    rcx,[rip+0x1b76]        # 0x7ff736723004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672148e     <main.main_Next+19>
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff736723004     140699747102724        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff736723004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x6` and is now `0x7ff736723004`. `rip` was `0x7ff736721487` and is now `0x7ff73672148e`. The instruction is 7 bytes long (`48 8d 0d 76 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 179, line 77: `mov edx, eax`

*load the throw*

```text
(gdb) x/i $rip
=> 0x7ff73672148e <main.main_Next+19>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721490     <main.main_Next+21>
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff736723004     140699747102724        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x4                4                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `4`. Before, `edx` held `3`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x3` and is now `0x4`. `rip` was `0x7ff73672148e` and is now `0x7ff736721490`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 179, line 78: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff736721490 <main.main_Next+21>:    call   0x7ff736722600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721495     <main.main_Next+26>
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `2`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x4` and is now `0x2`. `rcx` was `0x7ff736723004` and is now `0x5ffdb0`. `rdx` was `0x4` and is now `0x10000`. `rip` was `0x7ff736721490` and is now `0x7ff736721495`. The instruction is 5 bytes long (`e8 6b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 70 of 179, line 79: `dec ebx`

*one throw less*

```text
(gdb) x/i $rip
=> 0x7ff736721495 <main.main_Next+26>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721497     <main.main_Next+28>
* rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `ebx` held `7`. `dec` subtracts 1, and now it holds `6`.
- **Registers:**  `rbx` was `0x7` and is now `0x6`. `rip` was `0x7ff736721495` and is now `0x7ff736721497`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 179, line 80: `jnz .main_Next`

*repeat for all throws*

```text
(gdb) x/i $rip
=> 0x7ff736721497 <main.main_Next+28>:    jne    0x7ff73672147b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672147b     <main.main_Next>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff736721497` and is now `0x7ff73672147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 179, line 73: `mov ecx, SIDES`

*load the number of sides*

```text
(gdb) x/i $rip
=> 0x7ff73672147b <main.main_Next>:    mov    ecx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721480     <main.main_Next+5>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It puts the number `6` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x6`. `rip` was `0x7ff73672147b` and is now `0x7ff736721480`. The instruction is 5 bytes long (`b9 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 179, line 74: `call Random`

*throw the die*

```text
(gdb) x/i $rip
=> 0x7ff736721480 <main.main_Next+5>:    call   0x7ff736721450 <Random.Random_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721450     <Random.Random_Next>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff736721485`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Random`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff736721480` and is now `0x7ff736721450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `85 14 72 36 f7 7f 00 00`. As a number that is `0x7ff736721485`.

#### Step 74 of 179, line 48: `mov ecx, ecx`

*keep the count*

```text
(gdb) x/i $rip
=> 0x7ff736721450 <Random.Random_Next>:    mov    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721452     <Random.Random_Next…
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ecx`. The number is `6`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff736721450` and is now `0x7ff736721452`. The instruction is 2 bytes long (`89 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 179, line 49: `imul eax, [Seed], 1103515245`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x7ff736721452 <Random.Random_Next+2>:    imul   eax,DWORD PTR [rip+0x1ba4],0x41c64e6d        # 0x7ff736723000 <__data_start__>
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4
(gdb) stepi
(gdb) info registers
* rax 0xf94baef9         4182486777             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672145c     <Random.Random_Next…
  rbx 0x6                6                      r9  0x2042             8258                 * eflags 0xa87              [ CF PF SF IF OF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff736723000`. That is the place that we call `Seed`. It multiplies with a sign: -999580867 × 0x41c64e6d = -112480519. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0xf94baef9`. `rip` was `0x7ff736721452` and is now `0x7ff73672145c`. The instruction is 10 bytes long (`69 05 a4 1b 00 00 6d 4e c6 41`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the result did not fit. The other flags have no meaning after `imul`. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x7ff736723000` (`Seed`): `3d 9b 6b c4`. The lowest byte stands first. Reading does not change them. As a number that is `0xc46b9b3d` (with a sign that is -999580867).

#### Step 76 of 179, line 50: `add eax, 12345`

*and move them*

```text
(gdb) x/i $rip
=> 0x7ff73672145c <Random.Random_Next+12>:    add    eax,0x3039
(gdb) stepi
(gdb) info registers
* rax 0xf94bdf32         4182499122             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721461     <Random.Random_Next…
  rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x292              [ AF SF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `eax` held `0xf94baef9` (with a sign that is -112480519). The processor calculates -112480519 + 12345 = -112468174 and puts the result into `eax`.
- **Registers:**  `rax` was `0xf94baef9` and is now `0xf94bdf32`. `rip` was `0x7ff73672145c` and is now `0x7ff736721461`. The instruction is 5 bytes long (`05 39 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 77 of 179, line 51: `mov [Seed], eax`

*keep it for the next time*

```text
(gdb) x/i $rip
=> 0x7ff736721461 <Random.Random_Next+17>:    mov    DWORD PTR [rip+0x1b99],eax        # 0x7ff736723000 <__data_start__>
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x3d    0x9b    0x6b    0xc4
(gdb) stepi
(gdb) info registers
  rax 0xf94bdf32         4182499122             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721467     <Random.Random_Cut>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x292              [ AF SF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x32    0xdf    0x4b    0xf9
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x32    0xdf    0x4b    0xf9    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff736723000`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is `0xf94bdf32` (with a sign that is -112468174). Before, the memory at `[Seed]` held `0xc46b9b3d`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff736721461` and is now `0x7ff736721467`. The instruction is 6 bytes long (`89 05 99 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff736723000` (`Seed`) were `3d 9b 6b c4` and are now `32 df 4b f9`. The lowest byte stands first. As a number that is `0xf94bdf32` (with a sign that is -112468174).

#### Step 78 of 179, line 53: `shr eax, 16`

*the upper bits are better mixed*

```text
(gdb) x/i $rip
=> 0x7ff736721467 <Random.Random_Cut>:    shr    eax,0x10
(gdb) stepi
(gdb) info registers
* rax 0xf94b             63819                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672146a     <Random.Random_Cut+…
  rbx 0x6                6                      r9  0x2042             8258                 * eflags 0xa07              [ CF PF IF OF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x32    0xdf    0x4b    0xf9    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It moves all bits of `eax` 16 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1111 1001 0100 1011 1101 1111 0011 0010 before = -1124681740000 0000 0000 0000 1111 1001 0100 1011 after = 63819`
- **Registers:**  `rax` was `0xf94bdf32` and is now `0xf94b`. `rip` was `0x7ff736721467` and is now `0x7ff73672146a`. The instruction is 3 bytes long (`c1 e8 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 79 of 179, line 54: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff73672146a <Random.Random_Cut+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0xf94b             63819                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672146c     <Random.Random_Cut+…
  rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x32    0xdf    0x4b    0xf9    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 65536 (in hex `0x10000`).
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff73672146a` and is now `0x7ff73672146c`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. It was 1 before. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 80 of 179, line 55: `div ecx`

*edx is the remainder*

```text
(gdb) x/i $rip
=> 0x7ff73672146c <Random.Random_Cut+5>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x298c             10636                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672146e     <Random.Random_Cut+…
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x32    0xdf    0x4b    0xf9    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 63819. It is divided by `ecx`, which is 6. Division gives two results: 63819 : 6 = 10636, remainder 3. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0xf94b` and is now `0x298c`. `rdx` was `0x0` and is now `0x3`. `rip` was `0x7ff73672146c` and is now `0x7ff73672146e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 179, line 56: `mov eax, edx`

*give it back*

```text
(gdb) x/i $rip
=> 0x7ff73672146e <Random.Random_Cut+7>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721470     <Random.Random_Cut+…
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff736721485    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000004    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff736727040
0x5ffe88:    0x00007ff7367210c9    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x32    0xdf    0x4b    0xf9    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is `3`. Before, `eax` held 10636 (in hex `0x298c`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x298c` and is now `0x3`. `rip` was `0x7ff73672146e` and is now `0x7ff736721470`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 179, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff736721470 <Random.Random_Cut+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721485     <main.main_Next+10>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x32    0xdf    0x4b    0xf9    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff736721485`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff736721470` and is now `0x7ff736721485`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `85 14 72 36 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 83 of 179, line 75: `inc eax`

*from 1 to 6, not from 0 to 5*

```text
(gdb) x/i $rip
=> 0x7ff736721485 <main.main_Next+10>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721487     <main.main_Next+12>
  rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x32    0xdf    0x4b    0xf9    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `eax` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rax` was `0x3` and is now `0x4`. `rip` was `0x7ff736721485` and is now `0x7ff736721487`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 179, line 76: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff736721487 <main.main_Next+12>:    lea    rcx,[rip+0x1b76]        # 0x7ff736723004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73672148e     <main.main_Next+19>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff736723004     140699747102724        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x32    0xdf    0x4b    0xf9    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff736723004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x6` and is now `0x7ff736723004`. `rip` was `0x7ff736721487` and is now `0x7ff73672148e`. The instruction is 7 bytes long (`48 8d 0d 76 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 179, line 77: `mov edx, eax`

*load the throw*

```text
(gdb) x/i $rip
=> 0x7ff73672148e <main.main_Next+19>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721490     <main.main_Next+21>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff736723004     140699747102724        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x4                4                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x32    0xdf    0x4b    0xf9    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `4`. Before, `edx` held `3`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x3` and is now `0x4`. `rip` was `0x7ff73672148e` and is now `0x7ff736721490`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 179, line 78: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff736721490 <main.main_Next+21>:    call   0x7ff736722600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff736721495     <main.main_Next+26>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff736727048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de40           7462464                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff736727040    0x00007ff7367210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff736723000
0x7ff736723000 <__data_start__>:    0x32    0xdf    0x4b    0xf9    0x25    0x64    0x20    0x00
0x7ff736723008 <Text_End>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `2`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x4` and is now `0x2`. `rcx` was `0x7ff736723004` and is now `0x5ffdb0`. `rdx` was `0x4` and is now `0x10000`. `rip` was `0x7ff736721490` and is now `0x7ff736721495`. The instruction is 5 bytes long (`e8 6b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 86 of the 179 steps of `dice`.** You find all of them in the extra book [31-guess.pdf](../textbook/steps/31-guess.pdf).

---

## More Programs

The extra book [31-guess.pdf](../textbook/steps/31-guess.pdf) shows the steps of the other programs of this chapter, too: `again` (290), `chance` (59), `reverse` (185), `rounds` (250), `warm` (163).

[Back to Week 43](WEEK043.md)
