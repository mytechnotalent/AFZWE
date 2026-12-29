# Week 41a: Every Line and Every Step in GDB

This is the second notebook of [Week 41](WEEK041.md), *Input from the Keyboard: scanf, Lines of Text and Checking the Player*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `double.asm`: the source code

```nasm
;
; FILE: double.asm
;
; DESCRIPTION:
; Reads a number and doubles it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "A number, please: ", 0                             ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Answer:
  db        "Twice as much is %d", 10, 0                        ; answer
Text_Wrong:
  db        "That is not a number.", 10, 0                      ; line for nonsense

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Number:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for a number and shows its double.
;
; @details scanf gives back how many numbers it understood.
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
  lea       rdx, [Number]                                       ; load address of the number
  call      scanf                                               ; wait for the number
.main_Check:
  cmp       eax, 1                                              ; was one number understood?
  jne       .main_Wrong                                         ; no, complain
.main_Answer:
  mov       edx, [Number]                                       ; load the number
  add       edx, edx                                            ; double it
  lea       rcx, [Text_Answer]                                  ; load address of the answer
  jmp       .main_Show                                          ; skip the other part
.main_Wrong:
  lea       rcx, [Text_Wrong]                                   ; load address of the bad line
.main_Show:
  call      printf                                              ; show the chosen line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                            | **What it does**                                             |
| -------- | ----------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                       | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                     | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern scanf`                      | `scanf` is not in this file. The linker finds it in a library. |
| 17       | `global main`                       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 23       | `section .data`                     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 24       | `Text_Ask:`                         | A name for the memory that follows. In the code, `Text_Ask` is the address of its first byte, and `[Text_Ask]` is what lies there. |
| 25       | `db "A number, please: ", 0`        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 26       | `Format:`                           | A name for the memory that follows. In the code, `Format` is the address of its first byte, and `[Format]` is what lies there. |
| 27       | `db "%d", 0`                        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 28       | `Text_Answer:`                      | A name for the memory that follows. In the code, `Text_Answer` is the address of its first byte, and `[Text_Answer]` is what lies there. |
| 29       | `db "Twice as much is %d", 10, 0`   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `Text_Wrong:`                       | A name for the memory that follows. In the code, `Text_Wrong` is the address of its first byte, and `[Text_Wrong]` is what lies there. |
| 31       | `db "That is not a number.", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .bss`                      | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 38       | `Number:`                           | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 39       | `resd 1`                            | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 45       | `section .text`                     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `main:`                             | The function `main` begins here. What it does: Asks for a number and shows its double. |
| 56       | `.main_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `sub rsp, 40`                       | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 58       | `.main_Ask:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Ask`. |
| 59       | `lea rcx, [Text_Ask]`               | It works out the address of `Text_Ask` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `call printf`                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 61       | `lea rcx, [Format]`                 | It works out the address of `Format` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `lea rdx, [Number]`                 | It works out the address of `Number` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `call scanf`                        | It calls the function `scanf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `scanf`. When `scanf` is done, its `ret` comes back to the next line. What `scanf` does: reads and understands input. |
| 64       | `.main_Check:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Check`. |
| 65       | `cmp eax, 1`                        | It compares the number in `eax` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 66       | `jne .main_Wrong`                   | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Wrong`. If no, it simply goes on with the next line. |
| 67       | `.main_Answer:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Answer`. |
| 68       | `mov edx, [Number]`                 | It goes to the memory at the place that is called `Number`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 69       | `add edx, edx`                      | It adds the number in `edx` to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 70       | `lea rcx, [Text_Answer]`            | It works out the address of `Text_Answer` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `jmp .main_Show`                    | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 72       | `.main_Wrong:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Wrong`. |
| 73       | `lea rcx, [Text_Wrong]`             | It works out the address of `Text_Wrong` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `.main_Show:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 75       | `call printf`                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 76       | `.main_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 77       | `xor eax, eax`                      | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 78       | `add rsp, 40`                       | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 79       | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `double` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK041
PS> nasm -f win64 double.asm
PS> gcc double.obj -o double.exe
PS> gdb -q .\double.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run < double.in
Breakpoint 1, 0x00007ff72d541450 in main ()
(gdb) x/i $rip
=> 0x7ff72d541450 <main>:    sub    rsp,0x28
```

This program waits for the keyboard. For the book we typed this, one after the other: `21`. It stands in the file `double.in` next to the program. The sign `<` gives this file to the program instead of the keyboard, so that you see the same steps as in the book. `gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 41 double
```

#### Step 1 of 18, line 57: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff72d541450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff72d547190     140699594158480        r8  0x6cbcb0           7126192              * rip    0x7ff72d541454     <main.main_Ask>
  rbx 0x7ff72d547050     140699594158160        r9  0x6cd008           7131144                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5e84bf7a0a12     103924241140242        cs     0x33               51
  rdx 0x6cbc30           7126064                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff72d547050
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff72d541450` and is now `0x7ff72d541454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 18, line 59: `lea rcx, [Text_Ask]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff72d541454 <main.main_Ask>:    lea    rcx,[rip+0x1ba5]        # 0x7ff72d543000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff72d547190     140699594158480        r8  0x6cbcb0           7126192              * rip    0x7ff72d54145b     <main.main_Ask+7>
  rbx 0x7ff72d547050     140699594158160        r9  0x6cd008           7131144                eflags 0x206              [ PF IF ]
* rcx 0x7ff72d543000     140699594141696        r10 0x5e84bf7a0a12     103924241140242        cs     0x33               51
  rdx 0x6cbc30           7126064                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff72d547050
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72d543000` goes into `rcx`. This is the address of `Text_Ask`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff72d543000`. `rip` was `0x7ff72d541454` and is now `0x7ff72d54145b`. The instruction is 7 bytes long (`48 8d 0d a5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 18, line 60: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff72d54145b <main.main_Ask+7>:    call   0x7ff72d542630 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x12               18                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d541460     <main.main_Ask+12>
  rbx 0x7ff72d547050     140699594158160      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000006cbc30
0x5ffe70:    0x00000000006cbcb0    0x00000000006cd008
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 18 (in hex `0x12`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff72d547190` and is now `0x12`. `rcx` was `0x7ff72d543000` and is now `0x5ffdb0`. `rdx` was `0x6cbc30` and is now `0x10000`. `r8` was `0x6cbcb0` and is now `0x7ffffffffffffffc`. `r9` was `0x6cd008` and is now `0x2042`. `r10` was `0x5e84bf7a0a12` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff72d54145b` and is now `0x7ff72d541460`. The instruction is 5 bytes long (`e8 d0 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 18, line 61: `lea rcx, [Format]`

*load address of the format*

```text
(gdb) x/i $rip
=> 0x7ff72d541460 <main.main_Ask+12>:    lea    rcx,[rip+0x1bac]        # 0x7ff72d543013 <Format>
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d541467     <main.main_Ask+19>
  rbx 0x7ff72d547050     140699594158160        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff72d543013     140699594141715        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000006cbc30
0x5ffe70:    0x00000000006cbcb0    0x00000000006cd008
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72d543013` goes into `rcx`. This is the address of `Format`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff72d543013`. `rip` was `0x7ff72d541460` and is now `0x7ff72d541467`. The instruction is 7 bytes long (`48 8d 0d ac 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 18, line 62: `lea rdx, [Number]`

*load address of the number*

```text
(gdb) x/i $rip
=> 0x7ff72d541467 <main.main_Ask+19>:    lea    rdx,[rip+0x5bc2]        # 0x7ff72d547030 <Number>
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d54146e     <main.main_Ask+26>
  rbx 0x7ff72d547050     140699594158160        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff72d543013     140699594141715        r10 0x1                1                      cs     0x33               51
* rdx 0x7ff72d547030     140699594158128        r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000006cbc30
0x5ffe70:    0x00000000006cbcb0    0x00000000006cd008
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72d547030` goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff72d547030`. `rip` was `0x7ff72d541467` and is now `0x7ff72d54146e`. The instruction is 7 bytes long (`48 8d 15 c2 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 18, line 63: `call scanf`

*wait for the number*

```text
(gdb) x/i $rip
=> 0x7ff72d54146e <main.main_Ask+26>:    call   0x7ff72d5425e0 <scanf>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d541473     <main.main_Check>
  rbx 0x7ff72d547050     140699594158160      * r9  0x7ff72d547030     140699594158128        eflags 0x202              [ IF ]
* rcx 0x0                0                    * r10 0x15               21                     cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff72d547030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** It calls a function that we did not write: `scanf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x12` and is now `0x1`. `rcx` was `0x7ff72d543013` and is now `0x0`. `rdx` was `0x7ff72d547030` and is now `0x10000`. `r9` was `0x2042` and is now `0x7ff72d547030`. `r10` was `0x1` and is now `0x15`. `r11` was `0x5ffcb0` and is now `0x5ffd50`. `rip` was `0x7ff72d54146e` and is now `0x7ff72d541473`. The instruction is 5 bytes long (`e8 6d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 18, line 65: `cmp eax, 1`

*was one number understood?*

```text
(gdb) x/i $rip
=> 0x7ff72d541473 <main.main_Check>:    cmp    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d541476     <main.main_Check+3>
  rbx 0x7ff72d547050     140699594158160        r9  0x7ff72d547030     140699594158128      * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x15               21                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff72d547030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** `cmp` compares `eax`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff72d541473` and is now `0x7ff72d541476`. The instruction is 3 bytes long (`83 f8 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 18, line 66: `jne .main_Wrong`

*no, complain*

```text
(gdb) x/i $rip
=> 0x7ff72d541476 <main.main_Check+3>:    jne    0x7ff72d541489 <main.main_Wrong>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d541478     <main.main_Answer>
  rbx 0x7ff72d547050     140699594158160        r9  0x7ff72d547030     140699594158128        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x15               21                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff72d547030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff72d541476` and is now `0x7ff72d541478`. The instruction is 2 bytes long (`75 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 18, line 68: `mov edx, [Number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff72d541478 <main.main_Answer>:    mov    edx,DWORD PTR [rip+0x5bb2]        # 0x7ff72d547030 <Number>
(gdb) x/4xb 0x7ff72d547030
0x7ff72d547030 <Number>:    0x15    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d54147e     <main.main_Answer+6>
  rbx 0x7ff72d547050     140699594158160        r9  0x7ff72d547030     140699594158128        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x15               21                     cs     0x33               51
* rdx 0x15               21                     r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff72d547030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff72d547030
0x7ff72d547030 <Number>:    0x15    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff72d547030`. It copies 4 bytes from the memory at `[Number]` into `edx`. The number is 21 (in hex `0x15`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[Number]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x15`. `rip` was `0x7ff72d541478` and is now `0x7ff72d54147e`. The instruction is 6 bytes long (`8b 15 b2 5b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff72d547030`: `15 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 21 (in hex `0x15`).

#### Step 10 of 18, line 69: `add edx, edx`

*double it*

```text
(gdb) x/i $rip
=> 0x7ff72d54147e <main.main_Answer+6>:    add    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d541480     <main.main_Answer+8>
  rbx 0x7ff72d547050     140699594158160        r9  0x7ff72d547030     140699594158128      * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x15               21                     cs     0x33               51
* rdx 0x2a               42                     r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff72d547030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** `edx` held 21 (in hex `0x15`). `edx` holds 21 (in hex `0x15`). The processor calculates 21 + 21 = 42 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x15` and is now `0x2a`. `rip` was `0x7ff72d54147e` and is now `0x7ff72d541480`. The instruction is 2 bytes long (`01 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 18, line 70: `lea rcx, [Text_Answer]`

*load address of the answer*

```text
(gdb) x/i $rip
=> 0x7ff72d541480 <main.main_Answer+8>:    lea    rcx,[rip+0x1b8f]        # 0x7ff72d543016 <Text_Answer>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d541487     <main.main_Answer+1…
  rbx 0x7ff72d547050     140699594158160        r9  0x7ff72d547030     140699594158128        eflags 0x202              [ IF ]
* rcx 0x7ff72d543016     140699594141718        r10 0x15               21                     cs     0x33               51
  rdx 0x2a               42                     r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff72d547030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72d543016` goes into `rcx`. This is the address of `Text_Answer`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff72d543016`. `rip` was `0x7ff72d541480` and is now `0x7ff72d541487`. The instruction is 7 bytes long (`48 8d 0d 8f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 18, line 71: `jmp .main_Show`

*skip the other part*

```text
(gdb) x/i $rip
=> 0x7ff72d541487 <main.main_Answer+15>:    jmp    0x7ff72d541490 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d541490     <main.main_Show>
  rbx 0x7ff72d547050     140699594158160        r9  0x7ff72d547030     140699594158128        eflags 0x202              [ IF ]
  rcx 0x7ff72d543016     140699594141718        r10 0x15               21                     cs     0x33               51
  rdx 0x2a               42                     r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff72d547030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff72d541487` and is now `0x7ff72d541490`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 18, line 75: `call printf`

*show the chosen line*

```text
(gdb) x/i $rip
=> 0x7ff72d541490 <main.main_Show>:    call   0x7ff72d542630 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d541495     <main.main_Pop_Regi…
  rbx 0x7ff72d547050     140699594158160      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x7ffffffffffffffc    0x00007ff72d547030
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x14`. `rcx` was `0x7ff72d543016` and is now `0x5ffdb0`. `rdx` was `0x2a` and is now `0x10000`. `r9` was `0x7ff72d547030` and is now `0x2042`. `r10` was `0x15` and is now `0x5ffa7e`. `r11` was `0x5ffd50` and is now `0x5ffcb0`. `rip` was `0x7ff72d541490` and is now `0x7ff72d541495`. The instruction is 5 bytes long (`e8 9b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 18, line 77: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff72d541495 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d541497     <main.main_Pop_Regi…
  rbx 0x7ff72d547050     140699594158160        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x7ffffffffffffffc    0x00007ff72d547030
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x7ff72d541495` and is now `0x7ff72d541497`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 18, line 78: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff72d541497 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d54149b     <main.main_Pop_Regi…
  rbx 0x7ff72d547050     140699594158160        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff72d5410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff72d5414a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff72d541497` and is now `0x7ff72d54149b`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 16 of 18, line 79: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff72d54149b <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d5410c9     <__tmainCRTStartup+…
  rbx 0x7ff72d547050     140699594158160        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6cbc30           7126064                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6cbbc0           7125952                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff72d5414a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff72d5410c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff72d54149b` and is now `0x7ff72d5410c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 54 2d f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+38
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 17 of 18, line 66: `jne .main_Wrong`

*no, complain*

```text
(gdb) x/i $rip
=> 0x7ff72d541476 <main.main_Check+3>:    jne    0x7ff72d541489 <main.main_Wrong>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d541489     <main.main_Wrong>
  rbx 0x7ff72d547050     140699594158160        r9  0x7ff72d547030     140699594158128        eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x15               21                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x64bc30           6601776                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64bbc0           6601664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff72d547030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Wrong`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff72d541476` and is now `0x7ff72d541489`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 18, line 73: `lea rcx, [Text_Wrong]`

*load address of the bad line*

```text
(gdb) x/i $rip
=> 0x7ff72d541489 <main.main_Wrong>:    lea    rcx,[rip+0x1b9b]        # 0x7ff72d54302b <Text_Wrong>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72d541490     <main.main_Show>
  rbx 0x7ff72d547050     140699594158160        r9  0x7ff72d547030     140699594158128        eflags 0x206              [ PF IF ]
* rcx 0x7ff72d54302b     140699594141739        r10 0x15               21                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd50           6290768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x64bc30           6601776                es     0x2b               43
  rbp 0x7ff72d547058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64bbc0           6601664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff72d547030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff72d5410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72d54302b` goes into `rcx`. This is the address of `Text_Wrong`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff72d54302b`. `rip` was `0x7ff72d541489` and is now `0x7ff72d541490`. The instruction is 7 bytes long (`48 8d 0d 9b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `digits.asm`: the source code

```nasm
;
; FILE: digits.asm
;
; DESCRIPTION:
; Turns text into a number by hand.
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
Input:
  db        "507 keys", 0                                       ; pretend that somebody typed this
Text:
  db        "%d", 10, 0                                         ; line for the number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Turns digits into a number.
;
; @details It stops at the first letter that is no digit.
;
; @param   rcx  address of the text
; @retval  eax  the number
;
To_Number:
.To_Number_Start:
  xor       eax, eax                                            ; begin with 0
.To_Number_Next:
  movzx     r10d, byte [rcx]                                    ; load one letter
  sub       r10d, '0'                                           ; turn it into a digit
  cmp       r10d, 9                                             ; is it a digit?
  ja        .To_Number_Done                                     ; no, stop
  imul      eax, eax, 10                                        ; move all digits to the left
  add       eax, r10d                                           ; add the new one
  inc       rcx                                                 ; go to the next letter
  jmp       .To_Number_Next                                     ; go on
.To_Number_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the number at the start of a text.
;
; @details One more proves that it is a real number now.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Input]                                        ; load address of the text
  call      To_Number                                           ; turn it into a number
  inc       eax                                                 ; one more
.main_Show:
  mov       edx, eax                                            ; load the number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                 | **What it does**                                             |
| -------- | ------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`            | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`          | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`            | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`          | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Input:`                 | A name for the memory that follows. In the code, `Input` is the address of its first byte, and `[Input]` is what lies there. |
| 24       | `db "507 keys", 0`       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 25       | `Text:`                  | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "%d", 10, 0`         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`          | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `To_Number:`             | The function `To_Number` begins here. What it does: Turns digits into a number. |
| 43       | `.To_Number_Start:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Number_Start`. |
| 44       | `xor eax, eax`           | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 45       | `.To_Number_Next:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Number_Next`. |
| 46       | `movzx r10d, byte [rcx]` | It copies the number in memory at the address in `rcx` (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 47       | `sub r10d, '0'`          | It subtracts the letter 0 (code 48) from `r10d` (4 bytes). The difference stays in `r10d`. Writing to `r10d` sets the upper half of `r10` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 48       | `cmp r10d, 9`            | It compares the number in `r10d` (4 bytes) with the number 9. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 49       | `ja .To_Number_Done`     | It asks: was the first number above the second, without a sign? The flags know it: yes means CF is 0 and ZF is 0. If yes, the program goes on at `.To_Number_Done`. If no, it simply goes on with the next line. |
| 50       | `imul eax, eax, 10`      | It multiplies the number in `eax` by 10 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 51       | `add eax, r10d`          | It adds the number in `r10d` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 52       | `inc rcx`                | It adds 1 to `rcx` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 53       | `jmp .To_Number_Next`    | It jumps to `.To_Number_Next`, always, without a question. The program goes on there. No flag changes. |
| 54       | `.To_Number_Done:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Number_Done`. |
| 55       | `ret`                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 65       | `main:`                  | The function `main` begins here. What it does: Shows the number at the start of a text. |
| 66       | `.main_Push_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 67       | `sub rsp, 40`            | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 68       | `lea rcx, [Input]`       | It works out the address of `Input` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `call To_Number`         | It calls the function `To_Number`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `To_Number`. When `To_Number` is done, its `ret` comes back to the next line. What `To_Number` does: Turns digits into a number. |
| 70       | `inc eax`                | It adds 1 to `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 71       | `.main_Show:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 72       | `mov edx, eax`           | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 73       | `lea rcx, [Text]`        | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `call printf`            | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 75       | `.main_Pop_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 76       | `xor eax, eax`           | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 77       | `add rsp, 40`            | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 78       | `ret`                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `digits` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK041
PS> nasm -f win64 digits.asm
PS> gcc digits.obj -o digits.exe
PS> gdb -q .\digits.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7446f146c in main ()
(gdb) x/i $rip
=> 0x7ff7446f146c <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 41 digits
```

#### Step 1 of 40, line 67: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7446f146c <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7446f7170     140699981803888        r8  0x7f71e0           8352224              * rip    0x7ff7446f1470     <main+4>
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x88ab1a643d1d     150268463562013        cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7446f7040
0x5ffe80:    0x0000000000000001    0x00007ff7446f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff7446f146c` and is now `0x7ff7446f1470`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 40, line 68: `lea rcx, [Input]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff7446f1470 <main+4>:    lea    rcx,[rip+0x1b89]        # 0x7ff7446f3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7446f7170     140699981803888        r8  0x7f71e0           8352224              * rip    0x7ff7446f1477     <main+11>
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x206              [ PF IF ]
* rcx 0x7ff7446f3000     140699981787136        r10 0x88ab1a643d1d     150268463562013        cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7446f7040
0x5ffe80:    0x0000000000000001    0x00007ff7446f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7446f3000` goes into `rcx`. This is the address of `Input`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7446f3000`. `rip` was `0x7ff7446f1470` and is now `0x7ff7446f1477`. The instruction is 7 bytes long (`48 8d 0d 89 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 40, line 69: `call To_Number`

*turn it into a number*

```text
(gdb) x/i $rip
=> 0x7ff7446f1477 <main+11>:    call   0x7ff7446f1450 <To_Number.To_Number_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7446f7170     140699981803888        r8  0x7f71e0           8352224              * rip    0x7ff7446f1450     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x206              [ PF IF ]
  rcx 0x7ff7446f3000     140699981787136        r10 0x88ab1a643d1d     150268463562013        cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7446f147c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `To_Number`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7446f1477` and is now `0x7ff7446f1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `7c 14 6f 44 f7 7f 00 00`. As a number that is `0x7ff7446f147c`.

#### Step 4 of 40, line 44: `xor eax, eax`

*begin with 0*

```text
(gdb) x/i $rip
=> 0x7ff7446f1450 <To_Number.To_Number_Start>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7f71e0           8352224              * rip    0x7ff7446f1452     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7446f3000     140699981787136        r10 0x88ab1a643d1d     150268463562013        cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x446f7170`.
- **Registers:**  `rax` was `0x7ff7446f7170` and is now `0x0`. `rip` was `0x7ff7446f1450` and is now `0x7ff7446f1452`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 40, line 46: `movzx r10d, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7446f1452 <To_Number.To_Number_Next>:    movzx  r10d,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7f71e0           8352224              * rip    0x7ff7446f1456     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7446f3000     140699981787136      * r10 0x35               53                     cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7446f3000`. That is the address: `0x7ff7446f3000`. That is the place that we call `Input`. It takes the small number 53 (in hex `0x35`) from the memory at `[rcx]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 53 (in hex `0x35`).
- **Registers:**  `r10` was `0x88ab1a643d1d` and is now `0x35`. `rip` was `0x7ff7446f1452` and is now `0x7ff7446f1456`. The instruction is 4 bytes long (`44 0f b6 11`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7446f3000` (`Input`): `35`. The lowest byte stands first. Reading does not change them.

#### Step 6 of 40, line 47: `sub r10d, '0'`

*turn it into a digit*

```text
(gdb) x/i $rip
=> 0x7ff7446f1456 <To_Number.To_Number_Next+4>:    sub    r10d,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7f71e0           8352224              * rip    0x7ff7446f145a     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x206              [ PF IF ]
  rcx 0x7ff7446f3000     140699981787136      * r10 0x5                5                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 53 (in hex `0x35`). The processor calculates 53 − 48 = 5 and puts the result into `r10d`.
- **Registers:**  `r10` was `0x35` and is now `0x5`. `rip` was `0x7ff7446f1456` and is now `0x7ff7446f145a`. The instruction is 4 bytes long (`41 83 ea 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 40, line 48: `cmp r10d, 9`

*is it a digit?*

```text
(gdb) x/i $rip
=> 0x7ff7446f145a <To_Number.To_Number_Next+8>:    cmp    r10d,0x9
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7f71e0           8352224              * rip    0x7ff7446f145e     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7446f3000     140699981787136        r10 0x5                5                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `5`, with the number `9`. Secretly it subtracts: 5 − 9 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7446f145a` and is now `0x7ff7446f145e`. The instruction is 4 bytes long (`41 83 fa 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 40, line 49: `ja .To_Number_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x7ff7446f145e <To_Number.To_Number_Next+12>:    ja     0x7ff7446f146b <To_Number.To_Number_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7f71e0           8352224              * rip    0x7ff7446f1460     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7446f3000     140699981787136        r10 0x5                5                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7446f145e` and is now `0x7ff7446f1460`. The instruction is 2 bytes long (`77 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 40, line 50: `imul eax, eax, 10`

*move all digits to the left*

```text
(gdb) x/i $rip
=> 0x7ff7446f1460 <To_Number.To_Number_Next+14>:    imul   eax,eax,0xa
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7f71e0           8352224              * rip    0x7ff7446f1463     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x206              [ PF IF ]
  rcx 0x7ff7446f3000     140699981787136        r10 0x5                5                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 0 × 10 = 0. The result goes into `eax`.
- **Registers:**  `rip` was `0x7ff7446f1460` and is now `0x7ff7446f1463`. The instruction is 3 bytes long (`6b c0 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 40, line 51: `add eax, r10d`

*add the new one*

```text
(gdb) x/i $rip
=> 0x7ff7446f1463 <To_Number.To_Number_Next+17>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r8  0x7f71e0           8352224              * rip    0x7ff7446f1466     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x206              [ PF IF ]
  rcx 0x7ff7446f3000     140699981787136        r10 0x5                5                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held `0`. `r10d` holds `5`. The processor calculates 0 + 5 = 5 and puts the result into `eax`.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rip` was `0x7ff7446f1463` and is now `0x7ff7446f1466`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 40, line 52: `inc rcx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff7446f1466 <To_Number.To_Number_Next+20>:    inc    rcx
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7f71e0           8352224              * rip    0x7ff7446f1469     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x202              [ IF ]
* rcx 0x7ff7446f3001     140699981787137        r10 0x5                5                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `rcx` held `0x7ff7446f3000`. `inc` adds 1, and now it holds `0x7ff7446f3001`.
- **Registers:**  `rcx` was `0x7ff7446f3000` and is now `0x7ff7446f3001`. `rip` was `0x7ff7446f1466` and is now `0x7ff7446f1469`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 40, line 53: `jmp .To_Number_Next`

*go on*

```text
(gdb) x/i $rip
=> 0x7ff7446f1469 <To_Number.To_Number_Next+23>:    jmp    0x7ff7446f1452 <To_Number.To_Number_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7f71e0           8352224              * rip    0x7ff7446f1452     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x202              [ IF ]
  rcx 0x7ff7446f3001     140699981787137        r10 0x5                5                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Number_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7446f1469` and is now `0x7ff7446f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 40, line 46: `movzx r10d, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7446f1452 <To_Number.To_Number_Next>:    movzx  r10d,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff7446f3001
0x7ff7446f3001 <__data_start__+1>:    0x30
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7f71e0           8352224              * rip    0x7ff7446f1456     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x202              [ IF ]
  rcx 0x7ff7446f3001     140699981787137      * r10 0x30               48                     cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7446f3001
0x7ff7446f3001 <__data_start__+1>:    0x30
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7446f3001`. That is the address: `0x7ff7446f3001`. That is the place that we call `Input+1`. It takes the small number 48 (in hex `0x30`) from the memory at `[rcx]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 48 (in hex `0x30`).
- **Registers:**  `r10` was `0x5` and is now `0x30`. `rip` was `0x7ff7446f1452` and is now `0x7ff7446f1456`. The instruction is 4 bytes long (`44 0f b6 11`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7446f3001` (`Input+1`): `30`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 40, line 47: `sub r10d, '0'`

*turn it into a digit*

```text
(gdb) x/i $rip
=> 0x7ff7446f1456 <To_Number.To_Number_Next+4>:    sub    r10d,0x30
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7f71e0           8352224              * rip    0x7ff7446f145a     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7446f3001     140699981787137      * r10 0x0                0                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 48 (in hex `0x30`). The processor calculates 48 − 48 = 0 and puts the result into `r10d`.
- **Registers:**  `r10` was `0x30` and is now `0x0`. `rip` was `0x7ff7446f1456` and is now `0x7ff7446f145a`. The instruction is 4 bytes long (`41 83 ea 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 40, line 48: `cmp r10d, 9`

*is it a digit?*

```text
(gdb) x/i $rip
=> 0x7ff7446f145a <To_Number.To_Number_Next+8>:    cmp    r10d,0x9
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7f71e0           8352224              * rip    0x7ff7446f145e     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7446f3001     140699981787137        r10 0x0                0                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `0`, with the number `9`. Secretly it subtracts: 0 − 9 = -9. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7446f145a` and is now `0x7ff7446f145e`. The instruction is 4 bytes long (`41 83 fa 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 40, line 49: `ja .To_Number_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x7ff7446f145e <To_Number.To_Number_Next+12>:    ja     0x7ff7446f146b <To_Number.To_Number_Done>
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7f71e0           8352224              * rip    0x7ff7446f1460     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7446f3001     140699981787137        r10 0x0                0                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7446f145e` and is now `0x7ff7446f1460`. The instruction is 2 bytes long (`77 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 40, line 50: `imul eax, eax, 10`

*move all digits to the left*

```text
(gdb) x/i $rip
=> 0x7ff7446f1460 <To_Number.To_Number_Next+14>:    imul   eax,eax,0xa
(gdb) stepi
(gdb) info registers
* rax 0x32               50                     r8  0x7f71e0           8352224              * rip    0x7ff7446f1463     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x202              [ IF ]
  rcx 0x7ff7446f3001     140699981787137        r10 0x0                0                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 5 × 10 = 50. The result goes into `eax`.
- **Registers:**  `rax` was `0x5` and is now `0x32`. `rip` was `0x7ff7446f1460` and is now `0x7ff7446f1463`. The instruction is 3 bytes long (`6b c0 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 40, line 51: `add eax, r10d`

*add the new one*

```text
(gdb) x/i $rip
=> 0x7ff7446f1463 <To_Number.To_Number_Next+17>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x7f71e0           8352224              * rip    0x7ff7446f1466     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x202              [ IF ]
  rcx 0x7ff7446f3001     140699981787137        r10 0x0                0                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 50 (in hex `0x32`). `r10d` holds `0`. The processor calculates 50 + 0 = 50 and puts the result into `eax`.
- **Registers:**  `rip` was `0x7ff7446f1463` and is now `0x7ff7446f1466`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 40, line 52: `inc rcx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff7446f1466 <To_Number.To_Number_Next+20>:    inc    rcx
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x7f71e0           8352224              * rip    0x7ff7446f1469     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x202              [ IF ]
* rcx 0x7ff7446f3002     140699981787138        r10 0x0                0                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `rcx` held `0x7ff7446f3001`. `inc` adds 1, and now it holds `0x7ff7446f3002`.
- **Registers:**  `rcx` was `0x7ff7446f3001` and is now `0x7ff7446f3002`. `rip` was `0x7ff7446f1466` and is now `0x7ff7446f1469`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 40, line 53: `jmp .To_Number_Next`

*go on*

```text
(gdb) x/i $rip
=> 0x7ff7446f1469 <To_Number.To_Number_Next+23>:    jmp    0x7ff7446f1452 <To_Number.To_Number_Next>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x7f71e0           8352224              * rip    0x7ff7446f1452     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x202              [ IF ]
  rcx 0x7ff7446f3002     140699981787138        r10 0x0                0                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Number_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7446f1469` and is now `0x7ff7446f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 40, line 46: `movzx r10d, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7446f1452 <To_Number.To_Number_Next>:    movzx  r10d,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff7446f3002
0x7ff7446f3002 <__data_start__+2>:    0x37
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x7f71e0           8352224              * rip    0x7ff7446f1456     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x202              [ IF ]
  rcx 0x7ff7446f3002     140699981787138      * r10 0x37               55                     cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7446f3002
0x7ff7446f3002 <__data_start__+2>:    0x37
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7446f3002`. That is the address: `0x7ff7446f3002`. That is the place that we call `Input+2`. It takes the small number 55 (in hex `0x37`) from the memory at `[rcx]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 55 (in hex `0x37`).
- **Registers:**  `r10` was `0x0` and is now `0x37`. `rip` was `0x7ff7446f1452` and is now `0x7ff7446f1456`. The instruction is 4 bytes long (`44 0f b6 11`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7446f3002` (`Input+2`): `37`. The lowest byte stands first. Reading does not change them.

#### Step 22 of 40, line 47: `sub r10d, '0'`

*turn it into a digit*

```text
(gdb) x/i $rip
=> 0x7ff7446f1456 <To_Number.To_Number_Next+4>:    sub    r10d,0x30
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x7f71e0           8352224              * rip    0x7ff7446f145a     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x202              [ IF ]
  rcx 0x7ff7446f3002     140699981787138      * r10 0x7                7                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 55 (in hex `0x37`). The processor calculates 55 − 48 = 7 and puts the result into `r10d`.
- **Registers:**  `r10` was `0x37` and is now `0x7`. `rip` was `0x7ff7446f1456` and is now `0x7ff7446f145a`. The instruction is 4 bytes long (`41 83 ea 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 40, line 48: `cmp r10d, 9`

*is it a digit?*

```text
(gdb) x/i $rip
=> 0x7ff7446f145a <To_Number.To_Number_Next+8>:    cmp    r10d,0x9
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x7f71e0           8352224              * rip    0x7ff7446f145e     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7446f3002     140699981787138        r10 0x7                7                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `7`, with the number `9`. Secretly it subtracts: 7 − 9 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7446f145a` and is now `0x7ff7446f145e`. The instruction is 4 bytes long (`41 83 fa 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 40, line 49: `ja .To_Number_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x7ff7446f145e <To_Number.To_Number_Next+12>:    ja     0x7ff7446f146b <To_Number.To_Number_Done>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x7f71e0           8352224              * rip    0x7ff7446f1460     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7446f3002     140699981787138        r10 0x7                7                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7446f145e` and is now `0x7ff7446f1460`. The instruction is 2 bytes long (`77 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 40, line 50: `imul eax, eax, 10`

*move all digits to the left*

```text
(gdb) x/i $rip
=> 0x7ff7446f1460 <To_Number.To_Number_Next+14>:    imul   eax,eax,0xa
(gdb) stepi
(gdb) info registers
* rax 0x1f4              500                    r8  0x7f71e0           8352224              * rip    0x7ff7446f1463     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x202              [ IF ]
  rcx 0x7ff7446f3002     140699981787138        r10 0x7                7                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 50 × 10 = 500. The result goes into `eax`.
- **Registers:**  `rax` was `0x32` and is now `0x1f4`. `rip` was `0x7ff7446f1460` and is now `0x7ff7446f1463`. The instruction is 3 bytes long (`6b c0 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 40, line 51: `add eax, r10d`

*add the new one*

```text
(gdb) x/i $rip
=> 0x7ff7446f1463 <To_Number.To_Number_Next+17>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x1fb              507                    r8  0x7f71e0           8352224              * rip    0x7ff7446f1466     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x202              [ IF ]
  rcx 0x7ff7446f3002     140699981787138        r10 0x7                7                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 500 (in hex `0x1f4`). `r10d` holds `7`. The processor calculates 500 + 7 = 507 and puts the result into `eax`.
- **Registers:**  `rax` was `0x1f4` and is now `0x1fb`. `rip` was `0x7ff7446f1463` and is now `0x7ff7446f1466`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 40, line 52: `inc rcx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff7446f1466 <To_Number.To_Number_Next+20>:    inc    rcx
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r8  0x7f71e0           8352224              * rip    0x7ff7446f1469     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x206              [ PF IF ]
* rcx 0x7ff7446f3003     140699981787139        r10 0x7                7                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `rcx` held `0x7ff7446f3002`. `inc` adds 1, and now it holds `0x7ff7446f3003`.
- **Registers:**  `rcx` was `0x7ff7446f3002` and is now `0x7ff7446f3003`. `rip` was `0x7ff7446f1466` and is now `0x7ff7446f1469`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 40, line 53: `jmp .To_Number_Next`

*go on*

```text
(gdb) x/i $rip
=> 0x7ff7446f1469 <To_Number.To_Number_Next+23>:    jmp    0x7ff7446f1452 <To_Number.To_Number_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r8  0x7f71e0           8352224              * rip    0x7ff7446f1452     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x206              [ PF IF ]
  rcx 0x7ff7446f3003     140699981787139        r10 0x7                7                      cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Number_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7446f1469` and is now `0x7ff7446f1452`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 40, line 46: `movzx r10d, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7446f1452 <To_Number.To_Number_Next>:    movzx  r10d,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff7446f3003
0x7ff7446f3003 <__data_start__+3>:    0x20
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r8  0x7f71e0           8352224              * rip    0x7ff7446f1456     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x206              [ PF IF ]
  rcx 0x7ff7446f3003     140699981787139      * r10 0x20               32                     cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/1xb 0x7ff7446f3003
0x7ff7446f3003 <__data_start__+3>:    0x20
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7446f3003`. That is the address: `0x7ff7446f3003`. That is the place that we call `Input+3`. It takes the small number 32 (in hex `0x20`) from the memory at `[rcx]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 32 (in hex `0x20`).
- **Registers:**  `r10` was `0x7` and is now `0x20`. `rip` was `0x7ff7446f1452` and is now `0x7ff7446f1456`. The instruction is 4 bytes long (`44 0f b6 11`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7446f3003` (`Input+3`): `20`. The lowest byte stands first. Reading does not change them.

#### Step 30 of 40, line 47: `sub r10d, '0'`

*turn it into a digit*

```text
(gdb) x/i $rip
=> 0x7ff7446f1456 <To_Number.To_Number_Next+4>:    sub    r10d,0x30
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r8  0x7f71e0           8352224              * rip    0x7ff7446f145a     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7446f3003     140699981787139      * r10 0xfffffff0         4294967280             cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 32 (in hex `0x20`). The processor calculates 32 − 48 = -16 and puts the result into `r10d`.
- **Registers:**  `r10` was `0x20` and is now `0xfffffff0`. `rip` was `0x7ff7446f1456` and is now `0x7ff7446f145a`. The instruction is 4 bytes long (`41 83 ea 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 40, line 48: `cmp r10d, 9`

*is it a digit?*

```text
(gdb) x/i $rip
=> 0x7ff7446f145a <To_Number.To_Number_Next+8>:    cmp    r10d,0x9
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r8  0x7f71e0           8352224              * rip    0x7ff7446f145e     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x296              [ PF AF SF IF ]
  rcx 0x7ff7446f3003     140699981787139        r10 0xfffffff0         4294967280             cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `0xfffffff0` (with a sign that is -16), with the number `9`. Secretly it subtracts: -16 − 9 = -25. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7446f145a` and is now `0x7ff7446f145e`. The instruction is 4 bytes long (`41 83 fa 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 40, line 49: `ja .To_Number_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x7ff7446f145e <To_Number.To_Number_Next+12>:    ja     0x7ff7446f146b <To_Number.To_Number_Done>
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r8  0x7f71e0           8352224              * rip    0x7ff7446f146b     <To_Number.To_Numbe…
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x296              [ PF AF SF IF ]
  rcx 0x7ff7446f3003     140699981787139        r10 0xfffffff0         4294967280             cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7446f147c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7446f7040    0x0000000000000001
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 0, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.To_Number_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7446f145e` and is now `0x7ff7446f146b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 40, line 55: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7446f146b <To_Number.To_Number_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r8  0x7f71e0           8352224              * rip    0x7ff7446f147c     <main+16>
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x296              [ PF AF SF IF ]
  rcx 0x7ff7446f3003     140699981787139        r10 0xfffffff0         4294967280             cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7446f7040
0x5ffe80:    0x0000000000000001    0x00007ff7446f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7446f147c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7446f146b` and is now `0x7ff7446f147c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `7c 14 6f 44 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 34 of 40, line 70: `inc eax`

*one more*

```text
(gdb) x/i $rip
=> 0x7ff7446f147c <main+16>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x1fc              508                    r8  0x7f71e0           8352224              * rip    0x7ff7446f147e     <main.main_Show>
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144              * eflags 0x206              [ PF IF ]
  rcx 0x7ff7446f3003     140699981787139        r10 0xfffffff0         4294967280             cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7446f7040
0x5ffe80:    0x0000000000000001    0x00007ff7446f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 507 (in hex `0x1fb`). `inc` adds 1, and now it holds 508 (in hex `0x1fc`).
- **Registers:**  `rax` was `0x1fb` and is now `0x1fc`. `rip` was `0x7ff7446f147c` and is now `0x7ff7446f147e`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 40, line 72: `mov edx, eax`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7446f147e <main.main_Show>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1fc              508                    r8  0x7f71e0           8352224              * rip    0x7ff7446f1480     <main.main_Show+2>
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x206              [ PF IF ]
  rcx 0x7ff7446f3003     140699981787139        r10 0xfffffff0         4294967280             cs     0x33               51
* rdx 0x1fc              508                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7446f7040
0x5ffe80:    0x0000000000000001    0x00007ff7446f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 508 (in hex `0x1fc`). Before, `edx` held `0x7edef0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7edef0` and is now `0x1fc`. `rip` was `0x7ff7446f147e` and is now `0x7ff7446f1480`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 40, line 73: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7446f1480 <main.main_Show+2>:    lea    rcx,[rip+0x1b82]        # 0x7ff7446f3009 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x1fc              508                    r8  0x7f71e0           8352224              * rip    0x7ff7446f1487     <main.main_Show+9>
  rbx 0x7ff7446f7040     140699981803584        r9  0x7f36f8           8337144                eflags 0x206              [ PF IF ]
* rcx 0x7ff7446f3009     140699981787145        r10 0xfffffff0         4294967280             cs     0x33               51
  rdx 0x1fc              508                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7446f7040
0x5ffe80:    0x0000000000000001    0x00007ff7446f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7446f3009` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ff7446f3003` and is now `0x7ff7446f3009`. `rip` was `0x7ff7446f1480` and is now `0x7ff7446f1487`. The instruction is 7 bytes long (`48 8d 0d 82 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 40, line 74: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7446f1487 <main.main_Show+9>:    call   0x7ff7446f25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7446f148c     <main.main_Pop_Regi…
  rbx 0x7ff7446f7040     140699981803584      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000001fc
0x5ffe70:    0x00000000007f71e0    0x00000000007f36f8
0x5ffe80:    0x0000000000000001    0x00007ff7446f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1fc` and is now `0x4`. `rcx` was `0x7ff7446f3009` and is now `0x5ffdb0`. `rdx` was `0x1fc` and is now `0x10000`. `r8` was `0x7f71e0` and is now `0x7ffffffffffffffc`. `r9` was `0x7f36f8` and is now `0x2042`. `r10` was `0xfffffff0` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7446f1487` and is now `0x7ff7446f148c`. The instruction is 5 bytes long (`e8 54 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 40, line 76: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7446f148c <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7446f148e     <main.main_Pop_Regi…
  rbx 0x7ff7446f7040     140699981803584        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000001fc
0x5ffe70:    0x00000000007f71e0    0x00000000007f36f8
0x5ffe80:    0x0000000000000001    0x00007ff7446f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `4`.
- **Registers:**  `rax` was `0x4` and is now `0x0`. `rip` was `0x7ff7446f148c` and is now `0x7ff7446f148e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 40, line 77: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7446f148e <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7446f1492     <main.main_Pop_Regi…
  rbx 0x7ff7446f7040     140699981803584        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7446f10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7446f14a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff7446f148e` and is now `0x7ff7446f1492`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 40 of 40, line 78: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7446f1492 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7446f10c9     <__tmainCRTStartup+…
  rbx 0x7ff7446f7040     140699981803584        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff7446f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7446f14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/13xb 0x7ff7446f3000
0x7ff7446f3000 <__data_start__>:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x7ff7446f3008 <__data_start__+8>:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7446f10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7446f1492` and is now `0x7ff7446f10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 6f 44 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `name.asm`: the source code

```nasm
;
; FILE: name.asm
;
; DESCRIPTION:
; Asks for a name and greets.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NEW_LINE                      equ 10                            ; code of the Enter key
NO_MORE                       equ -1                            ; what getchar gives at the end
SIZE                          equ 16                            ; room for 15 letters and a 0

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "What is your name? ", 0                            ; question
Text_Hello:
  db        "Hello, %s! Your name has %d letters.", 10, 0       ; answer

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Name:
  resb      SIZE                                                ; the name that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads one line from the keyboard.
;
; @details It never writes more than fits, and it always ends with a 0.
;
; @param   rcx  address of the room
; @param   edx  size of the room in bytes
; @retval  eax  how many letters
;
Read_Line:
.Read_Line_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  lea       r13d, [rdx-1]                                       ; keep the size, without the 0
  mov       r12d, 0                                             ; no letter is read yet
.Read_Line_Next:
  call      getchar                                             ; read one letter
  cmp       eax, NEW_LINE                                       ; was it the Enter key?
  je        .Read_Line_Done                                     ; yes, the line is complete
  cmp       eax, NO_MORE                                        ; is there no more input?
  je        .Read_Line_Done                                     ; yes, stop
  cmp       r12d, r13d                                          ; is the room full?
  jge       .Read_Line_Next                                     ; yes, forget the letter
  mov       [rbx+r12], al                                       ; store the letter
  inc       r12d                                                ; count it
  jmp       .Read_Line_Next                                     ; go on
.Read_Line_Done:
  mov       byte [rbx+r12], 0                                   ; end the text
  mov       eax, r12d                                           ; load the count
.Read_Line_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Reads a name and shows it.
;
; @details A name that is too long is cut off.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Name]                                         ; load address of the room
  mov       edx, SIZE                                           ; load its size
  call      Read_Line                                           ; read the name
  mov       ebx, eax                                            ; keep the count
.main_Answer:
  lea       rcx, [Text_Hello]                                   ; load address of the line
  lea       rdx, [Name]                                         ; load address of the name
  mov       r8d, ebx                                            ; load the count
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                           | **What it does**                                             |
| -------- | -------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                      | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern getchar`                                   | `getchar` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                                    | `printf` is not in this file. The linker finds it in a library. |
| 17       | `global main`                                      | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `NEW_LINE equ 10`                                  | It gives a number a name: `NEW_LINE` means `10` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `NO_MORE equ -1`                                   | It gives a number a name: `NO_MORE` means `-1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 21       | `SIZE equ 16`                                      | It gives a number a name: `SIZE` means `16` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `section .data`                                    | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 28       | `Text_Ask:`                                        | A name for the memory that follows. In the code, `Text_Ask` is the address of its first byte, and `[Text_Ask]` is what lies there. |
| 29       | `db "What is your name? ", 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 30       | `Text_Hello:`                                      | A name for the memory that follows. In the code, `Text_Hello` is the address of its first byte, and `[Text_Hello]` is what lies there. |
| 31       | `db "Hello, %s! Your name has %d letters.", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .bss`                                     | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 38       | `Name:`                                            | A name for the memory that follows. In the code, `Name` is the address of its first byte, and `[Name]` is what lies there. |
| 39       | `resb SIZE`                                        | It reserves room in memory: `SIZE` times 1 byte. It is 0 when the program starts. |
| 45       | `section .text`                                    | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 56       | `Read_Line:`                                       | The function `Read_Line` begins here. What it does: Reads one line from the keyboard. |
| 57       | `.Read_Line_Push_Registers:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Line_Push_Registers`. |
| 58       | `push rbx`                                         | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 59       | `push r12`                                         | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 60       | `push r13`                                         | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 61       | `sub rsp, 32`                                      | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 62       | `mov rbx, rcx`                                     | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 63       | `lea r13d, [rdx-1]`                                | It works out the address in `rdx` minus 1 and puts this address into `r13d`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `mov r12d, 0`                                      | It puts the number 0 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 65       | `.Read_Line_Next:`                                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Line_Next`. |
| 66       | `call getchar`                                     | It calls the function `getchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `getchar`. When `getchar` is done, its `ret` comes back to the next line. What `getchar` does: reads one letter. |
| 67       | `cmp eax, NEW_LINE`                                | It compares the number in `eax` (4 bytes) with the number `NEW_LINE` (that is 10). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 68       | `je .Read_Line_Done`                               | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Read_Line_Done`. If no, it simply goes on with the next line. |
| 69       | `cmp eax, NO_MORE`                                 | It compares the number in `eax` (4 bytes) with the number `NO_MORE` (that is -1). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 70       | `je .Read_Line_Done`                               | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Read_Line_Done`. If no, it simply goes on with the next line. |
| 71       | `cmp r12d, r13d`                                   | It compares the number in `r12d` (4 bytes) with the number in `r13d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 72       | `jge .Read_Line_Next`                              | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.Read_Line_Next`. If no, it simply goes on with the next line. |
| 73       | `mov [rbx+r12], al`                                | It copies the number in `al` into the memory at the address in `rbx` plus `r12` (1 byte). The old number there is gone. No flag changes. |
| 74       | `inc r12d`                                         | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 75       | `jmp .Read_Line_Next`                              | It jumps to `.Read_Line_Next`, always, without a question. The program goes on there. No flag changes. |
| 76       | `.Read_Line_Done:`                                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Line_Done`. |
| 77       | `mov byte [rbx+r12], 0`                            | It copies the number 0 into the memory at the address in `rbx` plus `r12` (1 byte). The old number there is gone. No flag changes. |
| 78       | `mov eax, r12d`                                    | It copies the number in `r12d` into `eax`. `r12d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 79       | `.Read_Line_Pop_Registers:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Line_Pop_Registers`. |
| 80       | `add rsp, 32`                                      | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 81       | `pop r13`                                          | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 82       | `pop r12`                                          | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 83       | `pop rbx`                                          | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 84       | `ret`                                              | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 94       | `main:`                                            | The function `main` begins here. What it does: Reads a name and shows it. |
| 95       | `.main_Push_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 96       | `push rbx`                                         | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 97       | `sub rsp, 32`                                      | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 98       | `.main_Ask:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Ask`. |
| 99       | `lea rcx, [Text_Ask]`                              | It works out the address of `Text_Ask` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 100      | `call printf`                                      | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 101      | `lea rcx, [Name]`                                  | It works out the address of `Name` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 102      | `mov edx, SIZE`                                    | It puts the number `SIZE` (that is 16) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 103      | `call Read_Line`                                   | It calls the function `Read_Line`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Line`. When `Read_Line` is done, its `ret` comes back to the next line. What `Read_Line` does: Reads one line from the keyboard. |
| 104      | `mov ebx, eax`                                     | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 105      | `.main_Answer:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Answer`. |
| 106      | `lea rcx, [Text_Hello]`                            | It works out the address of `Text_Hello` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 107      | `lea rdx, [Name]`                                  | It works out the address of `Name` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 108      | `mov r8d, ebx`                                     | It copies the number in `ebx` into `r8d`. `ebx` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 109      | `call printf`                                      | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 110      | `.main_Pop_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 111      | `xor eax, eax`                                     | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 112      | `add rsp, 32`                                      | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 113      | `pop rbx`                                          | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 114      | `ret`                                              | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `name` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK041
PS> nasm -f win64 name.asm
PS> gcc name.obj -o name.exe
PS> gdb -q .\name.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run < name.in
Breakpoint 1, 0x00007ff6ef5b1495 in main ()
(gdb) x/i $rip
=> 0x7ff6ef5b1495 <main>:    push   rbx
```

This program waits for the keyboard. For the book we typed this, one after the other: `Ada`. It stands in the file `name.in` next to the program. The sign `<` gives this file to the program instead of the keyboard, so that you see the same steps as in the book. `gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 41 name
```

#### Step 1 of 63, line 96: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1495 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ef5b7190     140698554429840        r8  0x807340           8418112              * rip    0x7ff6ef5b1496     <main+1>
  rbx 0x7ff6ef5b7050     140698554429520        r9  0x803928           8403240                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfefea82bfeb1     280369696603825        cs     0x33               51
  rdx 0x7fdf60           8380256                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6ef5b14e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6ef5b7050` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6ef5b1495` and is now `0x7ff6ef5b1496`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `50 70 5b ef f6 7f 00 00`. As a number that is `0x7ff6ef5b7050`.

#### Step 2 of 63, line 97: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1496 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ef5b7190     140698554429840        r8  0x807340           8418112              * rip    0x7ff6ef5b149a     <main.main_Ask>
  rbx 0x7ff6ef5b7050     140698554429520        r9  0x803928           8403240                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfefea82bfeb1     280369696603825        cs     0x33               51
  rdx 0x7fdf60           8380256                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6ef5b7050
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff6ef5b1496` and is now `0x7ff6ef5b149a`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 63, line 99: `lea rcx, [Text_Ask]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b149a <main.main_Ask>:    lea    rcx,[rip+0x1b5f]        # 0x7ff6ef5b3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ef5b7190     140698554429840        r8  0x807340           8418112              * rip    0x7ff6ef5b14a1     <main.main_Ask+7>
  rbx 0x7ff6ef5b7050     140698554429520        r9  0x803928           8403240                eflags 0x206              [ PF IF ]
* rcx 0x7ff6ef5b3000     140698554413056        r10 0xfefea82bfeb1     280369696603825        cs     0x33               51
  rdx 0x7fdf60           8380256                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6ef5b7050
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6ef5b3000` goes into `rcx`. This is the address of `Text_Ask`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6ef5b3000`. `rip` was `0x7ff6ef5b149a` and is now `0x7ff6ef5b14a1`. The instruction is 7 bytes long (`48 8d 0d 5f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 63, line 100: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14a1 <main.main_Ask+7>:    call   0x7ff6ef5b2620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b14a6     <main.main_Ask+12>
  rbx 0x7ff6ef5b7050     140698554429520      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007fdf60
0x5ffe70:    0x0000000000807340    0x0000000000803928
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6ef5b7190` and is now `0x13`. `rcx` was `0x7ff6ef5b3000` and is now `0x5ffdb0`. `rdx` was `0x7fdf60` and is now `0x10000`. `r8` was `0x807340` and is now `0x7ffffffffffffffc`. `r9` was `0x803928` and is now `0x2042`. `r10` was `0xfefea82bfeb1` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff6ef5b14a1` and is now `0x7ff6ef5b14a6`. The instruction is 5 bytes long (`e8 7a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 63, line 101: `lea rcx, [Name]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14a6 <main.main_Ask+12>:    lea    rcx,[rip+0x5b83]        # 0x7ff6ef5b7030 <Name>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b14ad     <main.main_Ask+19>
  rbx 0x7ff6ef5b7050     140698554429520        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6ef5b7030     140698554429488        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007fdf60
0x5ffe70:    0x0000000000807340    0x0000000000803928
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6ef5b7030` goes into `rcx`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6ef5b7030`. `rip` was `0x7ff6ef5b14a6` and is now `0x7ff6ef5b14ad`. The instruction is 7 bytes long (`48 8d 0d 83 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 63, line 102: `mov edx, SIZE`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14ad <main.main_Ask+19>:    mov    edx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b14b2     <main.main_Ask+24>
  rbx 0x7ff6ef5b7050     140698554429520        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6ef5b7030     140698554429488        r10 0x1                1                      cs     0x33               51
* rdx 0x10               16                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007fdf60
0x5ffe70:    0x0000000000807340    0x0000000000803928
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x10`. `rip` was `0x7ff6ef5b14ad` and is now `0x7ff6ef5b14b2`. The instruction is 5 bytes long (`ba 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 63, line 103: `call Read_Line`

*read the name*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14b2 <main.main_Ask+24>:    call   0x7ff6ef5b1450 <Read_Line.Read_Line_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1450     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7050     140698554429520        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6ef5b7030     140698554429488        r10 0x1                1                      cs     0x33               51
  rdx 0x10               16                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6ef5b14b7    0x00007ffd15fe9e20
0x5ffe68:    0x00000000007fdf60    0x0000000000807340
0x5ffe78:    0x0000000000803928    0x00007ff6ef5b7050
0x5ffe88:    0x00007ff6ef5b10c9    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6ef5b14b7`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Read_Line`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6ef5b14b2` and is now `0x7ff6ef5b1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `b7 14 5b ef f6 7f 00 00`. As a number that is `0x7ff6ef5b14b7`.

#### Step 8 of 63, line 58: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1450 <Read_Line.Read_Line_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1451     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7050     140698554429520        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6ef5b7030     140698554429488        r10 0x1                1                      cs     0x33               51
  rdx 0x10               16                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007fdf60
0x5ffe70:    0x0000000000807340    0x0000000000803928
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff6ef5b7050` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff6ef5b1450` and is now `0x7ff6ef5b1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `50 70 5b ef f6 7f 00 00`. As a number that is `0x7ff6ef5b7050`.

#### Step 9 of 63, line 59: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1451 <Read_Line.Read_Line_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1453     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7050     140698554429520        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6ef5b7030     140698554429488        r10 0x1                1                      cs     0x33               51
  rdx 0x10               16                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff6ef5b7050
0x5ffe58:    0x00007ff6ef5b14b7    0x00007ffd15fe9e20
0x5ffe68:    0x00000000007fdf60    0x0000000000807340
0x5ffe78:    0x0000000000803928    0x00007ff6ef5b7050
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6ef5b1451` and is now `0x7ff6ef5b1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 10 of 63, line 60: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1453 <Read_Line.Read_Line_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1455     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7050     140698554429520        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6ef5b7030     140698554429488        r10 0x1                1                      cs     0x33               51
  rdx 0x10               16                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007fdf60
0x5ffe70:    0x0000000000807340    0x0000000000803928
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 8380256 (in hex `0x7fdf60`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff6ef5b1453` and is now `0x7ff6ef5b1455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `60 df 7f 00 00 00 00 00`. As a number that is 8380256 (in hex `0x7fdf60`).

#### Step 11 of 63, line 61: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1455 <Read_Line.Read_Line_Push_Registers+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1459     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7050     140698554429520        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6ef5b7030     140698554429488        r10 0x1                1                      cs     0x33               51
  rdx 0x10               16                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff6ef5b1455` and is now `0x7ff6ef5b1459`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 12 of 63, line 62: `mov rbx, rcx`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1459 <Read_Line.Read_Line_Push_Registers+9>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b145c     <Read_Line.Read_Lin…
* rbx 0x7ff6ef5b7030     140698554429488        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6ef5b7030     140698554429488        r10 0x1                1                      cs     0x33               51
  rdx 0x10               16                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is `0x7ff6ef5b7030`. Before, `rbx` held `0x7ff6ef5b7050`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff6ef5b7050` and is now `0x7ff6ef5b7030`. `rip` was `0x7ff6ef5b1459` and is now `0x7ff6ef5b145c`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 63, line 63: `lea r13d, [rdx-1]`

*keep the size, without the 0*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b145c <Read_Line.Read_Line_Push_Registers+12>:    lea    r13d,[rdx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1460     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6ef5b7030     140698554429488        r10 0x1                1                      cs     0x33               51
  rdx 0x10               16                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                   * r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rdx` holds 16 (in hex `0x10`). The result 15 (in hex `0xf`) goes into `r13d`.
- **Registers:**  `r13` was `0x7fdf60` and is now `0xf`. `rip` was `0x7ff6ef5b145c` and is now `0x7ff6ef5b1460`. The instruction is 4 bytes long (`44 8d 6a ff`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 63, line 64: `mov r12d, 0`

*no letter is read yet*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1460 <Read_Line.Read_Line_Push_Registers+16>:    mov    r12d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1466     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6ef5b7030     140698554429488        r10 0x1                1                      cs     0x33               51
  rdx 0x10               16                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It puts the number `0` into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff6ef5b1460` and is now `0x7ff6ef5b1466`. The instruction is 6 bytes long (`41 bc 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 63, line 66: `call getchar`

*read one letter*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1466 <Read_Line.Read_Line_Next>:    call   0x7ff6ef5b27b0 <getchar>
(gdb) nexti
(gdb) info registers
* rax 0x41               65                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b146b     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488      * r9  0x7fefa0           8384416              * eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `getchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 65 (in hex `0x41`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x13` and is now `0x41`. `rcx` was `0x7ff6ef5b7030` and is now `0x0`. `rdx` was `0x10` and is now `0x10000`. `r9` was `0x2042` and is now `0x7fefa0`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ffcb0` and is now `0x246`. `rip` was `0x7ff6ef5b1466` and is now `0x7ff6ef5b146b`. The instruction is 5 bytes long (`e8 45 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 63, line 67: `cmp eax, NEW_LINE`

*was it the Enter key?*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b146b <Read_Line.Read_Line_Next+5>:    cmp    eax,0xa
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b146e     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x7fefa0           8384416              * eflags 0x212              [ AF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 65 (in hex `0x41`), with the number 10 (in hex `0xa`). Secretly it subtracts: 65 − 10 = 55. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6ef5b146b` and is now `0x7ff6ef5b146e`. The instruction is 3 bytes long (`83 f8 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 63, line 68: `je .Read_Line_Done`

*yes, the line is complete*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b146e <Read_Line.Read_Line_Next+8>:    je     0x7ff6ef5b1483 <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1470     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x7fefa0           8384416                eflags 0x212              [ AF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6ef5b146e` and is now `0x7ff6ef5b1470`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 63, line 69: `cmp eax, NO_MORE`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1470 <Read_Line.Read_Line_Next+10>:    cmp    eax,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1473     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x7fefa0           8384416              * eflags 0x217              [ CF PF AF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 65 (in hex `0x41`), with the number `0xffffffff`. Secretly it subtracts: 65 − -1 = 66. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6ef5b1470` and is now `0x7ff6ef5b1473`. The instruction is 3 bytes long (`83 f8 ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 63, line 70: `je .Read_Line_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1473 <Read_Line.Read_Line_Next+13>:    je     0x7ff6ef5b1483 <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1475     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x7fefa0           8384416                eflags 0x217              [ CF PF AF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6ef5b1473` and is now `0x7ff6ef5b1475`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 63, line 71: `cmp r12d, r13d`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1475 <Read_Line.Read_Line_Next+15>:    cmp    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1478     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x7fefa0           8384416              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `cmp` compares `r12d`, which holds `0`, with `r13d`, which holds 15 (in hex `0xf`). Secretly it subtracts: 0 − 15 = -15. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6ef5b1475` and is now `0x7ff6ef5b1478`. The instruction is 3 bytes long (`45 39 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 63, line 72: `jge .Read_Line_Next`

*yes, forget the letter*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1478 <Read_Line.Read_Line_Next+18>:    jge    0x7ff6ef5b1466 <Read_Line.Read_Line_Next>
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b147a     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x7fefa0           8384416                eflags 0x293              [ CF AF SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6ef5b1478` and is now `0x7ff6ef5b147a`. The instruction is 2 bytes long (`7d ec`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 63, line 73: `mov [rbx+r12], al`

*store the letter*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b147a <Read_Line.Read_Line_Next+20>:    mov    BYTE PTR [rbx+r12*1],al
(gdb) x/1xb 0x7ff6ef5b7030
0x7ff6ef5b7030 <Name>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b147e     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x7fefa0           8384416                eflags 0x293              [ CF AF SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/1xb 0x7ff6ef5b7030
0x7ff6ef5b7030 <Name>:    0x41
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6ef5b7030` and `r12` holds `0`. It calculates `rbx+r12` and gets `0x7ff6ef5b7030`. It copies 1 byte from `al` into the memory at `[rbx+r12]`. The number is 65 (in hex `0x41`). Before, the memory at `[rbx+r12]` held `0`. That old number is gone now. `al` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6ef5b147a` and is now `0x7ff6ef5b147e`. The instruction is 4 bytes long (`42 88 04 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6ef5b7030` were `00` and are now `41`. The lowest byte stands first.

#### Step 23 of 63, line 74: `inc r12d`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b147e <Read_Line.Read_Line_Next+24>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1481     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x7fefa0           8384416              * eflags 0x203              [ CF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `r12d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff6ef5b147e` and is now `0x7ff6ef5b1481`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 63, line 75: `jmp .Read_Line_Next`

*go on*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1481 <Read_Line.Read_Line_Next+27>:    jmp    0x7ff6ef5b1466 <Read_Line.Read_Line_Next>
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1466     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x7fefa0           8384416                eflags 0x203              [ CF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Read_Line_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6ef5b1481` and is now `0x7ff6ef5b1466`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 63, line 66: `call getchar`

*read one letter*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1466 <Read_Line.Read_Line_Next>:    call   0x7ff6ef5b27b0 <getchar>
(gdb) nexti
(gdb) info registers
* rax 0x64               100                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b146b     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x0                0                    * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `getchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 100 (in hex `0x64`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x41` and is now `0x64`. `r9` was `0x7fefa0` and is now `0x0`. `r10` was `0x0` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff6ef5b1466` and is now `0x7ff6ef5b146b`. The instruction is 5 bytes long (`e8 45 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 63, line 67: `cmp eax, NEW_LINE`

*was it the Enter key?*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b146b <Read_Line.Read_Line_Next+5>:    cmp    eax,0xa
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b146e     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                    * eflags 0x216              [ PF AF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 100 (in hex `0x64`), with the number 10 (in hex `0xa`). Secretly it subtracts: 100 − 10 = 90. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6ef5b146b` and is now `0x7ff6ef5b146e`. The instruction is 3 bytes long (`83 f8 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 63, line 68: `je .Read_Line_Done`

*yes, the line is complete*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b146e <Read_Line.Read_Line_Next+8>:    je     0x7ff6ef5b1483 <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1470     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x216              [ PF AF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6ef5b146e` and is now `0x7ff6ef5b1470`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 63, line 69: `cmp eax, NO_MORE`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1470 <Read_Line.Read_Line_Next+10>:    cmp    eax,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1473     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                    * eflags 0x217              [ CF PF AF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 100 (in hex `0x64`), with the number `0xffffffff`. Secretly it subtracts: 100 − -1 = 101. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6ef5b1470` and is now `0x7ff6ef5b1473`. The instruction is 3 bytes long (`83 f8 ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 63, line 70: `je .Read_Line_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1473 <Read_Line.Read_Line_Next+13>:    je     0x7ff6ef5b1483 <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1475     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x217              [ CF PF AF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6ef5b1473` and is now `0x7ff6ef5b1475`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 63, line 71: `cmp r12d, r13d`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1475 <Read_Line.Read_Line_Next+15>:    cmp    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1478     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                    * eflags 0x293              [ CF AF SF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `cmp` compares `r12d`, which holds `1`, with `r13d`, which holds 15 (in hex `0xf`). Secretly it subtracts: 1 − 15 = -14. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6ef5b1475` and is now `0x7ff6ef5b1478`. The instruction is 3 bytes long (`45 39 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 63, line 72: `jge .Read_Line_Next`

*yes, forget the letter*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1478 <Read_Line.Read_Line_Next+18>:    jge    0x7ff6ef5b1466 <Read_Line.Read_Line_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b147a     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6ef5b1478` and is now `0x7ff6ef5b147a`. The instruction is 2 bytes long (`7d ec`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 63, line 73: `mov [rbx+r12], al`

*store the letter*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b147a <Read_Line.Read_Line_Next+20>:    mov    BYTE PTR [rbx+r12*1],al
(gdb) x/1xb 0x7ff6ef5b7031
0x7ff6ef5b7031 <Name+1>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b147e     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/1xb 0x7ff6ef5b7031
0x7ff6ef5b7031 <Name+1>:    0x64
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6ef5b7030` and `r12` holds `1`. It calculates `rbx+r12` and gets `0x7ff6ef5b7031`. It copies 1 byte from `al` into the memory at `[rbx+r12]`. The number is 100 (in hex `0x64`). Before, the memory at `[rbx+r12]` held `0`. That old number is gone now. `al` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6ef5b147a` and is now `0x7ff6ef5b147e`. The instruction is 4 bytes long (`42 88 04 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6ef5b7031` were `00` and are now `64`. The lowest byte stands first.

#### Step 33 of 63, line 74: `inc r12d`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b147e <Read_Line.Read_Line_Next+24>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1481     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                    * eflags 0x203              [ CF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `r12d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x7ff6ef5b147e` and is now `0x7ff6ef5b1481`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 63, line 75: `jmp .Read_Line_Next`

*go on*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1481 <Read_Line.Read_Line_Next+27>:    jmp    0x7ff6ef5b1466 <Read_Line.Read_Line_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1466     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x203              [ CF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Read_Line_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6ef5b1481` and is now `0x7ff6ef5b1466`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 63, line 66: `call getchar`

*read one letter*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1466 <Read_Line.Read_Line_Next>:    call   0x7ff6ef5b27b0 <getchar>
(gdb) nexti
(gdb) info registers
* rax 0x61               97                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b146b     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `getchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 97 (in hex `0x61`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x64` and is now `0x61`. `rip` was `0x7ff6ef5b1466` and is now `0x7ff6ef5b146b`. The instruction is 5 bytes long (`e8 45 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 63, line 67: `cmp eax, NEW_LINE`

*was it the Enter key?*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b146b <Read_Line.Read_Line_Next+5>:    cmp    eax,0xa
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b146e     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                    * eflags 0x212              [ AF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 97 (in hex `0x61`), with the number 10 (in hex `0xa`). Secretly it subtracts: 97 − 10 = 87. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6ef5b146b` and is now `0x7ff6ef5b146e`. The instruction is 3 bytes long (`83 f8 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 63, line 68: `je .Read_Line_Done`

*yes, the line is complete*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b146e <Read_Line.Read_Line_Next+8>:    je     0x7ff6ef5b1483 <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1470     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x212              [ AF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6ef5b146e` and is now `0x7ff6ef5b1470`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 63, line 69: `cmp eax, NO_MORE`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1470 <Read_Line.Read_Line_Next+10>:    cmp    eax,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1473     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                    * eflags 0x213              [ CF AF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 97 (in hex `0x61`), with the number `0xffffffff`. Secretly it subtracts: 97 − -1 = 98. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6ef5b1470` and is now `0x7ff6ef5b1473`. The instruction is 3 bytes long (`83 f8 ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 63, line 70: `je .Read_Line_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1473 <Read_Line.Read_Line_Next+13>:    je     0x7ff6ef5b1483 <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1475     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x213              [ CF AF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6ef5b1473` and is now `0x7ff6ef5b1475`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 63, line 71: `cmp r12d, r13d`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1475 <Read_Line.Read_Line_Next+15>:    cmp    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1478     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                    * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `cmp` compares `r12d`, which holds `2`, with `r13d`, which holds 15 (in hex `0xf`). Secretly it subtracts: 2 − 15 = -13. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6ef5b1475` and is now `0x7ff6ef5b1478`. The instruction is 3 bytes long (`45 39 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 63, line 72: `jge .Read_Line_Next`

*yes, forget the letter*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1478 <Read_Line.Read_Line_Next+18>:    jge    0x7ff6ef5b1466 <Read_Line.Read_Line_Next>
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b147a     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6ef5b1478` and is now `0x7ff6ef5b147a`. The instruction is 2 bytes long (`7d ec`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 63, line 73: `mov [rbx+r12], al`

*store the letter*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b147a <Read_Line.Read_Line_Next+20>:    mov    BYTE PTR [rbx+r12*1],al
(gdb) x/1xb 0x7ff6ef5b7032
0x7ff6ef5b7032 <Name+2>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b147e     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/1xb 0x7ff6ef5b7032
0x7ff6ef5b7032 <Name+2>:    0x61
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6ef5b7030` and `r12` holds `2`. It calculates `rbx+r12` and gets `0x7ff6ef5b7032`. It copies 1 byte from `al` into the memory at `[rbx+r12]`. The number is 97 (in hex `0x61`). Before, the memory at `[rbx+r12]` held `0`. That old number is gone now. `al` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6ef5b147a` and is now `0x7ff6ef5b147e`. The instruction is 4 bytes long (`42 88 04 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6ef5b7032` were `00` and are now `61`. The lowest byte stands first.

#### Step 43 of 63, line 74: `inc r12d`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b147e <Read_Line.Read_Line_Next+24>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1481     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                    * eflags 0x207              [ CF PF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `r12d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r12` was `0x2` and is now `0x3`. `rip` was `0x7ff6ef5b147e` and is now `0x7ff6ef5b1481`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 63, line 75: `jmp .Read_Line_Next`

*go on*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1481 <Read_Line.Read_Line_Next+27>:    jmp    0x7ff6ef5b1466 <Read_Line.Read_Line_Next>
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1466     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x207              [ CF PF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Read_Line_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6ef5b1481` and is now `0x7ff6ef5b1466`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 63, line 66: `call getchar`

*read one letter*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1466 <Read_Line.Read_Line_Next>:    call   0x7ff6ef5b27b0 <getchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b146b     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `getchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x61` and is now `0xa`. `rip` was `0x7ff6ef5b1466` and is now `0x7ff6ef5b146b`. The instruction is 5 bytes long (`e8 45 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 63, line 67: `cmp eax, NEW_LINE`

*was it the Enter key?*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b146b <Read_Line.Read_Line_Next+5>:    cmp    eax,0xa
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b146e     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number 10 (in hex `0xa`). Secretly it subtracts: 10 − 10 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6ef5b146b` and is now `0x7ff6ef5b146e`. The instruction is 3 bytes long (`83 f8 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 63, line 68: `je .Read_Line_Done`

*yes, the line is complete*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b146e <Read_Line.Read_Line_Next+8>:    je     0x7ff6ef5b1483 <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1483     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Read_Line_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6ef5b146e` and is now `0x7ff6ef5b1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 63, line 77: `mov byte [rbx+r12], 0`

*end the text*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1483 <Read_Line.Read_Line_Done>:    mov    BYTE PTR [rbx+r12*1],0x0
(gdb) x/1xb 0x7ff6ef5b7033
0x7ff6ef5b7033 <Name+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1488     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/1xb 0x7ff6ef5b7033
0x7ff6ef5b7033 <Name+3>:    0x00
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6ef5b7030` and `r12` holds `3`. It calculates `rbx+r12` and gets `0x7ff6ef5b7033`. It puts the number `0` into the memory at `[rbx+r12]`. That fills 1 byte. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff6ef5b1483` and is now `0x7ff6ef5b1488`. The instruction is 5 bytes long (`42 c6 04 23 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6ef5b7033`: `00`. The same bytes stood there before, so nothing looks different.

#### Step 49 of 63, line 78: `mov eax, r12d`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1488 <Read_Line.Read_Line_Done+5>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b148b     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe30:    0x00007ff6ef5b7030    0x00000000005ffe68
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `3`. Before, `eax` held 10 (in hex `0xa`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xa` and is now `0x3`. `rip` was `0x7ff6ef5b1488` and is now `0x7ff6ef5b148b`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 63, line 80: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b148b <Read_Line.Read_Line_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b148f     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000007fdf60    0x0000000000000001
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007fdf60
0x5ffe70:    0x0000000000807340    0x0000000000803928
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff6ef5b148b` and is now `0x7ff6ef5b148f`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 63, line 81: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b148f <Read_Line.Read_Line_Pop_Registers+4>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1491     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                   * r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff6ef5b7050
0x5ffe58:    0x00007ff6ef5b14b7    0x00007ffd15fe9e20
0x5ffe68:    0x00000000007fdf60    0x0000000000807340
0x5ffe78:    0x0000000000803928    0x00007ff6ef5b7050
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 8380256 (in hex `0x7fdf60`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe48`. `r13` was `0xf` and is now `0x7fdf60`. `rip` was `0x7ff6ef5b148f` and is now `0x7ff6ef5b1491`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `60 df 7f 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 63, line 82: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1491 <Read_Line.Read_Line_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1493     <Read_Line.Read_Lin…
  rbx 0x7ff6ef5b7030     140698554429488        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ef5b7050    0x00007ff6ef5b14b7
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007fdf60
0x5ffe70:    0x0000000000807340    0x0000000000803928
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x3` and is now `0x1`. `rip` was `0x7ff6ef5b1491` and is now `0x7ff6ef5b1493`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 63, line 83: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1493 <Read_Line.Read_Line_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b1494     <Read_Line.Read_Lin…
* rbx 0x7ff6ef5b7050     140698554429520        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6ef5b14b7    0x00007ffd15fe9e20
0x5ffe68:    0x00000000007fdf60    0x0000000000807340
0x5ffe78:    0x0000000000803928    0x00007ff6ef5b7050
0x5ffe88:    0x00007ff6ef5b10c9    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6ef5b7050`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x7ff6ef5b7030` and is now `0x7ff6ef5b7050`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6ef5b1493` and is now `0x7ff6ef5b1494`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `50 70 5b ef f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 54 of 63, line 84: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b1494 <Read_Line.Read_Line_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b14b7     <main.main_Ask+29>
  rbx 0x7ff6ef5b7050     140698554429520        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007fdf60
0x5ffe70:    0x0000000000807340    0x0000000000803928
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6ef5b14b7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6ef5b1494` and is now `0x7ff6ef5b14b7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `b7 14 5b ef f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 55 of 63, line 104: `mov ebx, eax`

*keep the count*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14b7 <main.main_Ask+29>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b14b9     <main.main_Answer>
* rbx 0x3                3                      r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007fdf60
0x5ffe70:    0x0000000000807340    0x0000000000803928
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `3`. Before, `ebx` held `0xef5b7050`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff6ef5b7050` and is now `0x3`. `rip` was `0x7ff6ef5b14b7` and is now `0x7ff6ef5b14b9`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 63, line 106: `lea rcx, [Text_Hello]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14b9 <main.main_Answer>:    lea    rcx,[rip+0x1b54]        # 0x7ff6ef5b3014 <Text_Hello>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b14c0     <main.main_Answer+7>
  rbx 0x3                3                      r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff6ef5b3014     140698554413076        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007fdf60
0x5ffe70:    0x0000000000807340    0x0000000000803928
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6ef5b3014` goes into `rcx`. This is the address of `Text_Hello`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff6ef5b3014`. `rip` was `0x7ff6ef5b14b9` and is now `0x7ff6ef5b14c0`. The instruction is 7 bytes long (`48 8d 0d 54 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 63, line 107: `lea rdx, [Name]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14c0 <main.main_Answer+7>:    lea    rdx,[rip+0x5b69]        # 0x7ff6ef5b7030 <Name>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b14c7     <main.main_Answer+1…
  rbx 0x3                3                      r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff6ef5b3014     140698554413076        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
* rdx 0x7ff6ef5b7030     140698554429488        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007fdf60
0x5ffe70:    0x0000000000807340    0x0000000000803928
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6ef5b7030` goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff6ef5b7030`. `rip` was `0x7ff6ef5b14c0` and is now `0x7ff6ef5b14c7`. The instruction is 7 bytes long (`48 8d 15 69 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 63, line 108: `mov r8d, ebx`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14c7 <main.main_Answer+14>:    mov    r8d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                    * r8  0x3                3                    * rip    0x7ff6ef5b14ca     <main.main_Answer+1…
  rbx 0x3                3                      r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff6ef5b3014     140698554413076        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x7ff6ef5b7030     140698554429488        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007fdf60
0x5ffe70:    0x0000000000807340    0x0000000000803928
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r8d`. The number is `3`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x3`. `rip` was `0x7ff6ef5b14c7` and is now `0x7ff6ef5b14ca`. The instruction is 3 bytes long (`41 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 63, line 109: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14ca <main.main_Answer+17>:    call   0x7ff6ef5b2620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x25               37                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b14cf     <main.main_Pop_Regi…
  rbx 0x3                3                    * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff6ef5b7030
0x5ffe70:    0x0000000000000003    0x0000000000000000
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 37 (in hex `0x25`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x25`. `rcx` was `0x7ff6ef5b3014` and is now `0x5ffdb0`. `rdx` was `0x7ff6ef5b7030` and is now `0x10000`. `r8` was `0x3` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x7ffd15fe9e80` and is now `0x5ffa7f`. `r11` was `0x246` and is now `0x5ffcb0`. `rip` was `0x7ff6ef5b14ca` and is now `0x7ff6ef5b14cf`. The instruction is 5 bytes long (`e8 51 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 63, line 111: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14cf <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b14d1     <main.main_Pop_Regi…
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff6ef5b7030
0x5ffe70:    0x0000000000000003    0x0000000000000000
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 37 (in hex `0x25`).
- **Registers:**  `rax` was `0x25` and is now `0x0`. `rip` was `0x7ff6ef5b14cf` and is now `0x7ff6ef5b14d1`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 63, line 112: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14d1 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b14d5     <main.main_Pop_Regi…
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6ef5b7050    0x00007ff6ef5b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6ef5b14e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff6ef5b14d1` and is now `0x7ff6ef5b14d5`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 62 of 63, line 113: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14d5 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b14d6     <main.main_Pop_Regi…
* rbx 0x7ff6ef5b7050     140698554429520        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6ef5b10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6ef5b14e0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6ef5b7050`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x3` and is now `0x7ff6ef5b7050`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6ef5b14d5` and is now `0x7ff6ef5b14d6`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `50 70 5b ef f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 63, line 114: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6ef5b14d6 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ef5b10c9     <__tmainCRTStartup+…
  rbx 0x7ff6ef5b7050     140698554429520        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6ef5b7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6ef5b14e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/58xb 0x7ff6ef5b3000
0x7ff6ef5b3000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x7ff6ef5b3008 <__data_start__+8>:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x7ff6ef5b3010 <__data_start__+16>:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x7ff6ef5b3018 <Text_Hello+4>:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x7ff6ef5b3020 <Text_Hello+12>:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x7ff6ef5b3028 <Text_Hello+20>:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x7ff6ef5b3030 <Text_Hello+28>:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x7ff6ef5b3038 <Text_Hello+36>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6ef5b10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6ef5b14d6` and is now `0x7ff6ef5b10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 5b ef f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [29-input.pdf](../textbook/steps/29-input.pdf) shows the steps of the other programs of this chapter, too: `adding` (44), `broken` (4), `order` (7), `walk` (777), `yesno` (56).

[Back to Week 41](WEEK041.md)
