# Week 57a: Every Line and Every Step in GDB

This is the second notebook of [Week 57](WEEK057.md), *Sorting: Insertion Sort and Counting Steps*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `search.asm`: the source code

```nasm
;
; FILE: search.asm
;
; DESCRIPTION:
; Finds a number in a sorted list.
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
Numbers:
  dd        10, 20, 30, 50, 60, 80                              ; must be sorted
Text:
  db        "%d: index %d", 10, 0                               ; line for one search

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Searches a number in a sorted list.
;
; @details It always asks for the middle. Half of the list falls away.
;
; @param   rcx  address of the list
; @param   edx  the number
; @param   r8d  how many
; @retval  eax  index of the number, or -1
;
Search:
.Search_Start:
  xor       r10d, r10d                                          ; lowest index that is possible
  lea       r11d, [r8-1]                                        ; highest index that is possible
.Search_Look:
  mov       eax, -1                                             ; expect that it is not there
  cmp       r10d, r11d                                          ; is anything left?
  jg        .Search_Done                                        ; no, stop
  lea       eax, [r10+r11]                                      ; add both ends
  shr       eax, 1                                              ; the half is the middle
  cmp       [rcx+rax*4], edx                                    ; compare with the middle
  je        .Search_Done                                        ; found
  jl        .Search_Right                                       ; the middle is too small
  lea       r11d, [rax-1]                                       ; go on in the left half
  jmp       .Search_Look                                        ; look again
.Search_Right:
  lea       r10d, [rax+1]                                       ; go on in the right half
  jmp       .Search_Look                                        ; look again
.Search_Done:
  ret                                                           ; return to caller

;
; @brief   Searches 60 and 40.
;
; @details -1 means that the number is not in the list.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 60                                             ; load the number
  mov       r8d, 6                                              ; load the count
  call      Search                                              ; search it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, 60                                             ; load the number
  mov       r8d, eax                                            ; load the index
  call      printf                                              ; show it
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 40                                             ; load the number
  mov       r8d, 6                                              ; load the count
  call      Search                                              ; search it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, 40                                             ; load the number
  mov       r8d, eax                                            ; load the index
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
| 23       | `Numbers:`                  | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 24       | `dd 10, 20, 30, 50, 60, 80` | It writes 6 numbers into memory. `dd` means 4 bytes for each number. |
| 25       | `Text:`                     | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "%d: index %d", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `Search:`                   | The function `Search` begins here. What it does: Searches a number in a sorted list. |
| 45       | `.Search_Start:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Search_Start`. |
| 46       | `xor r10d, r10d`            | It compares `r10d` with itself, bit by bit. Equal bits give 0, so `r10d` becomes 0. This is the short way to write 0 into a register. Writing to `r10d` sets the upper half of `r10` to 0. ZF becomes 1. |
| 47       | `lea r11d, [r8-1]`          | It works out the address in `r8` minus 1 and puts this address into `r11d`. It only calculates: it does not read the memory. No flag changes. |
| 48       | `.Search_Look:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Search_Look`. |
| 49       | `mov eax, -1`               | It puts the number -1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 50       | `cmp r10d, r11d`            | It compares the number in `r10d` (4 bytes) with the number in `r11d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 51       | `jg .Search_Done`           | It asks: was the first number greater, with a sign? The flags know it: yes means ZF is 0, and SF and OF are the same. If yes, the program goes on at `.Search_Done`. If no, it simply goes on with the next line. |
| 52       | `lea eax, [r10+r11]`        | It works out the address in `r10` plus `r11` and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 53       | `shr eax, 1`                | It moves all bits of `eax` 1 place to the right. Zeros come in at the left. That is the same as dividing by 2, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 54       | `cmp [rcx+rax*4], edx`      | It compares the number in memory at the address in `rcx` plus `rax` times 4 (4 bytes) with the number in `edx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 55       | `je .Search_Done`           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Search_Done`. If no, it simply goes on with the next line. |
| 56       | `jl .Search_Right`          | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Search_Right`. If no, it simply goes on with the next line. |
| 57       | `lea r11d, [rax-1]`         | It works out the address in `rax` minus 1 and puts this address into `r11d`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `jmp .Search_Look`          | It jumps to `.Search_Look`, always, without a question. The program goes on there. No flag changes. |
| 59       | `.Search_Right:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Search_Right`. |
| 60       | `lea r10d, [rax+1]`         | It works out the address in `rax` plus 1 and puts this address into `r10d`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `jmp .Search_Look`          | It jumps to `.Search_Look`, always, without a question. The program goes on there. No flag changes. |
| 62       | `.Search_Done:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Search_Done`. |
| 63       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 73       | `main:`                     | The function `main` begins here. What it does: Searches 60 and 40. |
| 74       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 75       | `sub rsp, 40`               | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 76       | `lea rcx, [Numbers]`        | It works out the address of `Numbers` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `mov edx, 60`               | It puts the number 60 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 78       | `mov r8d, 6`                | It puts the number 6 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 79       | `call Search`               | It calls the function `Search`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Search`. When `Search` is done, its `ret` comes back to the next line. What `Search` does: Searches a number in a sorted list. |
| 80       | `lea rcx, [Text]`           | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `mov edx, 60`               | It puts the number 60 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 82       | `mov r8d, eax`              | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 83       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 84       | `lea rcx, [Numbers]`        | It works out the address of `Numbers` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 85       | `mov edx, 40`               | It puts the number 40 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 86       | `mov r8d, 6`                | It puts the number 6 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 87       | `call Search`               | It calls the function `Search`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Search`. When `Search` is done, its `ret` comes back to the next line. What `Search` does: Searches a number in a sorted list. |
| 88       | `lea rcx, [Text]`           | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 89       | `mov edx, 40`               | It puts the number 40 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 90       | `mov r8d, eax`              | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 91       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 92       | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 93       | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 94       | `add rsp, 40`               | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 95       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `search` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK057
PS> nasm -f win64 search.asm
PS> gcc search.obj -o search.exe
PS> gdb -q .\search.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7f54e147b in main ()
(gdb) x/i $rip
=> 0x7ff7f54e147b <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 57 search
```

#### Step 1 of 76, line 75: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f54e147b <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f54e7170     140702949208432        r8  0x107280           1077888              * rip    0x7ff7f54e147f     <main+4>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2958a6ad155c     45460730221916         cs     0x33               51
  rdx 0xfdf60            1040224                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f54e7040
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff7f54e147b` and is now `0x7ff7f54e147f`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 76, line 76: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff7f54e147f <main+4>:    lea    rcx,[rip+0x1b7a]        # 0x7ff7f54e3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f54e7170     140702949208432        r8  0x107280           1077888              * rip    0x7ff7f54e1486     <main+11>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x206              [ PF IF ]
* rcx 0x7ff7f54e3000     140702949191680        r10 0x2958a6ad155c     45460730221916         cs     0x33               51
  rdx 0xfdf60            1040224                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f54e7040
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7f54e3000` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7f54e3000`. `rip` was `0x7ff7f54e147f` and is now `0x7ff7f54e1486`. The instruction is 7 bytes long (`48 8d 0d 7a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 76, line 77: `mov edx, 60`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1486 <main+11>:    mov    edx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f54e7170     140702949208432        r8  0x107280           1077888              * rip    0x7ff7f54e148b     <main+16>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x206              [ PF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x2958a6ad155c     45460730221916         cs     0x33               51
* rdx 0x3c               60                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f54e7040
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `edx`. That fills 4 bytes. Before, `edx` held `0xfdf60`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xfdf60` and is now `0x3c`. `rip` was `0x7ff7f54e1486` and is now `0x7ff7f54e148b`. The instruction is 5 bytes long (`ba 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 76, line 78: `mov r8d, 6`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff7f54e148b <main+16>:    mov    r8d,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f54e7170     140702949208432      * r8  0x6                6                    * rip    0x7ff7f54e1491     <main+22>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x206              [ PF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x2958a6ad155c     45460730221916         cs     0x33               51
  rdx 0x3c               60                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f54e7040
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `6` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x107280`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x107280` and is now `0x6`. `rip` was `0x7ff7f54e148b` and is now `0x7ff7f54e1491`. The instruction is 6 bytes long (`41 b8 06 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 76, line 79: `call Search`

*search it*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1491 <main+22>:    call   0x7ff7f54e1450 <Search.Search_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f54e7170     140702949208432        r8  0x6                6                    * rip    0x7ff7f54e1450     <Search.Search_Star…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x206              [ PF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x2958a6ad155c     45460730221916         cs     0x33               51
  rdx 0x3c               60                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7f54e1496`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Search`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7f54e1491` and is now `0x7ff7f54e1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `96 14 4e f5 f7 7f 00 00`. As a number that is `0x7ff7f54e1496`.

#### Step 6 of 76, line 46: `xor r10d, r10d`

*lowest index that is possible*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1450 <Search.Search_Start>:    xor    r10d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f54e7170     140702949208432        r8  0x6                6                    * rip    0x7ff7f54e1453     <Search.Search_Star…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3000     140702949191680      * r10 0x0                0                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r10d`. Before, it held `0xa6ad155c`.
- **Registers:**  `r10` was `0x2958a6ad155c` and is now `0x0`. `rip` was `0x7ff7f54e1450` and is now `0x7ff7f54e1453`. The instruction is 3 bytes long (`45 31 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 76, line 47: `lea r11d, [r8-1]`

*highest index that is possible*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1453 <Search.Search_Start+3>:    lea    r11d,[r8-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f54e7170     140702949208432        r8  0x6                6                    * rip    0x7ff7f54e1457     <Search.Search_Look>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x3c               60                   * r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r8` holds `6`. The result `5` goes into `r11d`.
- **Registers:**  `r11` was `0x5ffe88` and is now `0x5`. `rip` was `0x7ff7f54e1453` and is now `0x7ff7f54e1457`. The instruction is 4 bytes long (`45 8d 58 ff`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 76, line 49: `mov eax, -1`

*expect that it is not there*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1457 <Search.Search_Look>:    mov    eax,0xffffffff
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e145c     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `eax`. That fills 4 bytes. Before, `eax` held `0xf54e7170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7f54e7170` and is now `0xffffffff`. `rip` was `0x7ff7f54e1457` and is now `0x7ff7f54e145c`. The instruction is 5 bytes long (`b8 ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 76, line 50: `cmp r10d, r11d`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff7f54e145c <Search.Search_Look+5>:    cmp    r10d,r11d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e145f     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `0`, with `r11d`, which holds `5`. Secretly it subtracts: 0 − 5 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f54e145c` and is now `0x7ff7f54e145f`. The instruction is 3 bytes long (`45 39 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 76, line 51: `jg .Search_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x7ff7f54e145f <Search.Search_Look+8>:    jg     0x7ff7f54e147a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e1461     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f54e145f` and is now `0x7ff7f54e1461`. The instruction is 2 bytes long (`7f 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 76, line 52: `lea eax, [r10+r11]`

*add both ends*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1461 <Search.Search_Look+10>:    lea    eax,[r10+r11*1]
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r8  0x6                6                    * rip    0x7ff7f54e1465     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r10` holds `0` and `r11` holds `5`. The result `5` goes into `eax`.
- **Registers:**  `rax` was `0xffffffff` and is now `0x5`. `rip` was `0x7ff7f54e1461` and is now `0x7ff7f54e1465`. The instruction is 4 bytes long (`43 8d 04 1a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 76, line 53: `shr eax, 1`

*the half is the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1465 <Search.Search_Look+14>:    shr    eax,1
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x6                6                    * rip    0x7ff7f54e1467     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000              * eflags 0x203              [ CF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `eax` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0101 before = 50000 0000 0000 0000 0000 0000 0000 0010 after = 2`
- **Registers:**  `rax` was `0x5` and is now `0x2`. `rip` was `0x7ff7f54e1465` and is now `0x7ff7f54e1467`. The instruction is 2 bytes long (`d1 e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the last bit that fell out was 1. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 76, line 54: `cmp [rcx+rax*4], edx`

*compare with the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1467 <Search.Search_Look+16>:    cmp    DWORD PTR [rcx+rax*4],edx
(gdb) x/4xb 0x7ff7f54e3008
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x6                6                    * rip    0x7ff7f54e146a     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7f54e3008
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7f54e3000` and `rax` holds `2`. It calculates `rcx+rax*4` and gets `0x7ff7f54e3008`. That is the place that we call `Numbers+8`. `cmp` compares the memory at `[rcx+rax*4]`, which holds 30 (in hex `0x1e`), with `edx`, which holds 60 (in hex `0x3c`). Secretly it subtracts: 30 − 60 = -30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f54e1467` and is now `0x7ff7f54e146a`. The instruction is 3 bytes long (`39 14 81`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f54e3008` (`Numbers+8`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 14 of 76, line 55: `je .Search_Done`

*found*

```text
(gdb) x/i $rip
=> 0x7ff7f54e146a <Search.Search_Look+19>:    je     0x7ff7f54e147a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x6                6                    * rip    0x7ff7f54e146c     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f54e146a` and is now `0x7ff7f54e146c`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 76, line 56: `jl .Search_Right`

*the middle is too small*

```text
(gdb) x/i $rip
=> 0x7ff7f54e146c <Search.Search_Look+21>:    jl     0x7ff7f54e1474 <Search.Search_Right>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x6                6                    * rip    0x7ff7f54e1474     <Search.Search_Righ…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Search_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7f54e146c` and is now `0x7ff7f54e1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 76, line 60: `lea r10d, [rax+1]`

*go on in the right half*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1474 <Search.Search_Right>:    lea    r10d,[rax+0x1]
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x6                6                    * rip    0x7ff7f54e1478     <Search.Search_Righ…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680      * r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `2`. The result `3` goes into `r10d`.
- **Registers:**  `r10` was `0x0` and is now `0x3`. `rip` was `0x7ff7f54e1474` and is now `0x7ff7f54e1478`. The instruction is 4 bytes long (`44 8d 50 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 76, line 61: `jmp .Search_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1478 <Search.Search_Right+4>:    jmp    0x7ff7f54e1457 <Search.Search_Look>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x6                6                    * rip    0x7ff7f54e1457     <Search.Search_Look>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Search_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7f54e1478` and is now `0x7ff7f54e1457`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 76, line 49: `mov eax, -1`

*expect that it is not there*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1457 <Search.Search_Look>:    mov    eax,0xffffffff
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e145c     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `eax`. That fills 4 bytes. Before, `eax` held `2`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x2` and is now `0xffffffff`. `rip` was `0x7ff7f54e1457` and is now `0x7ff7f54e145c`. The instruction is 5 bytes long (`b8 ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 76, line 50: `cmp r10d, r11d`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff7f54e145c <Search.Search_Look+5>:    cmp    r10d,r11d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e145f     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `3`, with `r11d`, which holds `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f54e145c` and is now `0x7ff7f54e145f`. The instruction is 3 bytes long (`45 39 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 76, line 51: `jg .Search_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x7ff7f54e145f <Search.Search_Look+8>:    jg     0x7ff7f54e147a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e1461     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f54e145f` and is now `0x7ff7f54e1461`. The instruction is 2 bytes long (`7f 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 76, line 52: `lea eax, [r10+r11]`

*add both ends*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1461 <Search.Search_Look+10>:    lea    eax,[r10+r11*1]
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r8  0x6                6                    * rip    0x7ff7f54e1465     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r10` holds `3` and `r11` holds `5`. The result `8` goes into `eax`.
- **Registers:**  `rax` was `0xffffffff` and is now `0x8`. `rip` was `0x7ff7f54e1461` and is now `0x7ff7f54e1465`. The instruction is 4 bytes long (`43 8d 04 1a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 76, line 53: `shr eax, 1`

*the half is the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1465 <Search.Search_Look+14>:    shr    eax,1
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r8  0x6                6                    * rip    0x7ff7f54e1467     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000              * eflags 0x202              [ IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `eax` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 1000 before = 80000 0000 0000 0000 0000 0000 0000 0100 after = 4`
- **Registers:**  `rax` was `0x8` and is now `0x4`. `rip` was `0x7ff7f54e1465` and is now `0x7ff7f54e1467`. The instruction is 2 bytes long (`d1 e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 76, line 54: `cmp [rcx+rax*4], edx`

*compare with the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1467 <Search.Search_Look+16>:    cmp    DWORD PTR [rcx+rax*4],edx
(gdb) x/4xb 0x7ff7f54e3010
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6                6                    * rip    0x7ff7f54e146a     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7f54e3010
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7f54e3000` and `rax` holds `4`. It calculates `rcx+rax*4` and gets `0x7ff7f54e3010`. That is the place that we call `Numbers+16`. `cmp` compares the memory at `[rcx+rax*4]`, which holds 60 (in hex `0x3c`), with `edx`, which holds 60 (in hex `0x3c`). Secretly it subtracts: 60 − 60 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f54e1467` and is now `0x7ff7f54e146a`. The instruction is 3 bytes long (`39 14 81`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f54e3010` (`Numbers+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 24 of 76, line 55: `je .Search_Done`

*found*

```text
(gdb) x/i $rip
=> 0x7ff7f54e146a <Search.Search_Look+19>:    je     0x7ff7f54e147a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6                6                    * rip    0x7ff7f54e147a     <Search.Search_Done>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e1496    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f54e7040    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Search_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7f54e146a` and is now `0x7ff7f54e147a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 76, line 63: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7f54e147a <Search.Search_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6                6                    * rip    0x7ff7f54e1496     <main+27>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f54e7040
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7f54e1496`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7f54e147a` and is now `0x7ff7f54e1496`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `96 14 4e f5 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 26 of 76, line 80: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1496 <main+27>:    lea    rcx,[rip+0x1b7b]        # 0x7ff7f54e3018 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6                6                    * rip    0x7ff7f54e149d     <main+34>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7f54e3018     140702949191704        r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f54e7040
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7f54e3018` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ff7f54e3000` and is now `0x7ff7f54e3018`. `rip` was `0x7ff7f54e1496` and is now `0x7ff7f54e149d`. The instruction is 7 bytes long (`48 8d 0d 7b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 76, line 81: `mov edx, 60`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7f54e149d <main+34>:    mov    edx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6                6                    * rip    0x7ff7f54e14a2     <main+39>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3018     140702949191704        r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f54e7040
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `edx`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7f54e149d` and is now `0x7ff7f54e14a2`. The instruction is 5 bytes long (`ba 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 76, line 82: `mov r8d, eax`

*load the index*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14a2 <main+39>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x4                4                    * r8  0x4                4                    * rip    0x7ff7f54e14a5     <main+42>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x103858           1063000                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3018     140702949191704        r10 0x3                3                      cs     0x33               51
  rdx 0x3c               60                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f54e7040
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `4`. Before, `r8d` held `6`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x6` and is now `0x4`. `rip` was `0x7ff7f54e14a2` and is now `0x7ff7f54e14a5`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 76, line 83: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14a5 <main+42>:    call   0x7ff7f54e2620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f54e14aa     <main+47>
  rbx 0x7ff7f54e7040     140702949208128      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000003c
0x5ffe70:    0x0000000000000004    0x0000000000103858
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 12 (in hex `0xc`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x4` and is now `0xc`. `rcx` was `0x7ff7f54e3018` and is now `0x5ffdb0`. `rdx` was `0x3c` and is now `0x10000`. `r8` was `0x4` and is now `0x7ffffffffffffffc`. `r9` was `0x103858` and is now `0x2042`. `r10` was `0x3` and is now `0x5ffa7f`. `r11` was `0x5` and is now `0x5ffcb0`. `rip` was `0x7ff7f54e14a5` and is now `0x7ff7f54e14aa`. The instruction is 5 bytes long (`e8 76 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 76, line 84: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14aa <main+47>:    lea    rcx,[rip+0x1b4f]        # 0x7ff7f54e3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f54e14b1     <main+54>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7f54e3000     140702949191680        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000003c
0x5ffe70:    0x0000000000000004    0x0000000000103858
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7f54e3000` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7f54e3000`. `rip` was `0x7ff7f54e14aa` and is now `0x7ff7f54e14b1`. The instruction is 7 bytes long (`48 8d 0d 4f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 76, line 85: `mov edx, 40`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14b1 <main+54>:    mov    edx,0x28
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f54e14b6     <main+59>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x28               40                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000003c
0x5ffe70:    0x0000000000000004    0x0000000000103858
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x28`. `rip` was `0x7ff7f54e14b1` and is now `0x7ff7f54e14b6`. The instruction is 5 bytes long (`ba 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 76, line 86: `mov r8d, 6`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14b6 <main+59>:    mov    r8d,0x6
(gdb) stepi
(gdb) info registers
  rax 0xc                12                   * r8  0x6                6                    * rip    0x7ff7f54e14bc     <main+65>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x28               40                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000003c
0x5ffe70:    0x0000000000000004    0x0000000000103858
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `6` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x6`. `rip` was `0x7ff7f54e14b6` and is now `0x7ff7f54e14bc`. The instruction is 6 bytes long (`41 b8 06 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 76, line 87: `call Search`

*search it*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14bc <main+65>:    call   0x7ff7f54e1450 <Search.Search_Start>
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x6                6                    * rip    0x7ff7f54e1450     <Search.Search_Star…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x28               40                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7f54e14c1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Search`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7f54e14bc` and is now `0x7ff7f54e1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `c1 14 4e f5 f7 7f 00 00`. As a number that is `0x7ff7f54e14c1`.

#### Step 34 of 76, line 46: `xor r10d, r10d`

*lowest index that is possible*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1450 <Search.Search_Start>:    xor    r10d,r10d
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x6                6                    * rip    0x7ff7f54e1453     <Search.Search_Star…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3000     140702949191680      * r10 0x0                0                      cs     0x33               51
  rdx 0x28               40                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r10d`. Before, it held 6290047 (in hex `0x5ffa7f`).
- **Registers:**  `r10` was `0x5ffa7f` and is now `0x0`. `rip` was `0x7ff7f54e1450` and is now `0x7ff7f54e1453`. The instruction is 3 bytes long (`45 31 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 76, line 47: `lea r11d, [r8-1]`

*highest index that is possible*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1453 <Search.Search_Start+3>:    lea    r11d,[r8-0x1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x6                6                    * rip    0x7ff7f54e1457     <Search.Search_Look>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x28               40                   * r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r8` holds `6`. The result `5` goes into `r11d`.
- **Registers:**  `r11` was `0x5ffcb0` and is now `0x5`. `rip` was `0x7ff7f54e1453` and is now `0x7ff7f54e1457`. The instruction is 4 bytes long (`45 8d 58 ff`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 76, line 49: `mov eax, -1`

*expect that it is not there*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1457 <Search.Search_Look>:    mov    eax,0xffffffff
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e145c     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `eax`. That fills 4 bytes. Before, `eax` held 12 (in hex `0xc`). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xc` and is now `0xffffffff`. `rip` was `0x7ff7f54e1457` and is now `0x7ff7f54e145c`. The instruction is 5 bytes long (`b8 ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 76, line 50: `cmp r10d, r11d`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff7f54e145c <Search.Search_Look+5>:    cmp    r10d,r11d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e145f     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `0`, with `r11d`, which holds `5`. Secretly it subtracts: 0 − 5 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f54e145c` and is now `0x7ff7f54e145f`. The instruction is 3 bytes long (`45 39 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 76, line 51: `jg .Search_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x7ff7f54e145f <Search.Search_Look+8>:    jg     0x7ff7f54e147a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e1461     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f54e145f` and is now `0x7ff7f54e1461`. The instruction is 2 bytes long (`7f 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 76, line 52: `lea eax, [r10+r11]`

*add both ends*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1461 <Search.Search_Look+10>:    lea    eax,[r10+r11*1]
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r8  0x6                6                    * rip    0x7ff7f54e1465     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r10` holds `0` and `r11` holds `5`. The result `5` goes into `eax`.
- **Registers:**  `rax` was `0xffffffff` and is now `0x5`. `rip` was `0x7ff7f54e1461` and is now `0x7ff7f54e1465`. The instruction is 4 bytes long (`43 8d 04 1a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 76, line 53: `shr eax, 1`

*the half is the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1465 <Search.Search_Look+14>:    shr    eax,1
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x6                6                    * rip    0x7ff7f54e1467     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x203              [ CF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `eax` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0101 before = 50000 0000 0000 0000 0000 0000 0000 0010 after = 2`
- **Registers:**  `rax` was `0x5` and is now `0x2`. `rip` was `0x7ff7f54e1465` and is now `0x7ff7f54e1467`. The instruction is 2 bytes long (`d1 e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the last bit that fell out was 1. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 76, line 54: `cmp [rcx+rax*4], edx`

*compare with the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1467 <Search.Search_Look+16>:    cmp    DWORD PTR [rcx+rax*4],edx
(gdb) x/4xb 0x7ff7f54e3008
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x6                6                    * rip    0x7ff7f54e146a     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7f54e3008
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7f54e3000` and `rax` holds `2`. It calculates `rcx+rax*4` and gets `0x7ff7f54e3008`. That is the place that we call `Numbers+8`. `cmp` compares the memory at `[rcx+rax*4]`, which holds 30 (in hex `0x1e`), with `edx`, which holds 40 (in hex `0x28`). Secretly it subtracts: 30 − 40 = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f54e1467` and is now `0x7ff7f54e146a`. The instruction is 3 bytes long (`39 14 81`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f54e3008` (`Numbers+8`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 42 of 76, line 55: `je .Search_Done`

*found*

```text
(gdb) x/i $rip
=> 0x7ff7f54e146a <Search.Search_Look+19>:    je     0x7ff7f54e147a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x6                6                    * rip    0x7ff7f54e146c     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f54e146a` and is now `0x7ff7f54e146c`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 76, line 56: `jl .Search_Right`

*the middle is too small*

```text
(gdb) x/i $rip
=> 0x7ff7f54e146c <Search.Search_Look+21>:    jl     0x7ff7f54e1474 <Search.Search_Right>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x6                6                    * rip    0x7ff7f54e1474     <Search.Search_Righ…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x0                0                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Search_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7f54e146c` and is now `0x7ff7f54e1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 76, line 60: `lea r10d, [rax+1]`

*go on in the right half*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1474 <Search.Search_Right>:    lea    r10d,[rax+0x1]
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x6                6                    * rip    0x7ff7f54e1478     <Search.Search_Righ…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680      * r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `2`. The result `3` goes into `r10d`.
- **Registers:**  `r10` was `0x0` and is now `0x3`. `rip` was `0x7ff7f54e1474` and is now `0x7ff7f54e1478`. The instruction is 4 bytes long (`44 8d 50 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 76, line 61: `jmp .Search_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1478 <Search.Search_Right+4>:    jmp    0x7ff7f54e1457 <Search.Search_Look>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x6                6                    * rip    0x7ff7f54e1457     <Search.Search_Look>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Search_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7f54e1478` and is now `0x7ff7f54e1457`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 76, line 49: `mov eax, -1`

*expect that it is not there*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1457 <Search.Search_Look>:    mov    eax,0xffffffff
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e145c     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `eax`. That fills 4 bytes. Before, `eax` held `2`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x2` and is now `0xffffffff`. `rip` was `0x7ff7f54e1457` and is now `0x7ff7f54e145c`. The instruction is 5 bytes long (`b8 ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 76, line 50: `cmp r10d, r11d`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff7f54e145c <Search.Search_Look+5>:    cmp    r10d,r11d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e145f     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `3`, with `r11d`, which holds `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f54e145c` and is now `0x7ff7f54e145f`. The instruction is 3 bytes long (`45 39 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 76, line 51: `jg .Search_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x7ff7f54e145f <Search.Search_Look+8>:    jg     0x7ff7f54e147a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e1461     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f54e145f` and is now `0x7ff7f54e1461`. The instruction is 2 bytes long (`7f 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 76, line 52: `lea eax, [r10+r11]`

*add both ends*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1461 <Search.Search_Look+10>:    lea    eax,[r10+r11*1]
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r8  0x6                6                    * rip    0x7ff7f54e1465     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r10` holds `3` and `r11` holds `5`. The result `8` goes into `eax`.
- **Registers:**  `rax` was `0xffffffff` and is now `0x8`. `rip` was `0x7ff7f54e1461` and is now `0x7ff7f54e1465`. The instruction is 4 bytes long (`43 8d 04 1a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 76, line 53: `shr eax, 1`

*the half is the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1465 <Search.Search_Look+14>:    shr    eax,1
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r8  0x6                6                    * rip    0x7ff7f54e1467     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `eax` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 1000 before = 80000 0000 0000 0000 0000 0000 0000 0100 after = 4`
- **Registers:**  `rax` was `0x8` and is now `0x4`. `rip` was `0x7ff7f54e1465` and is now `0x7ff7f54e1467`. The instruction is 2 bytes long (`d1 e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 76, line 54: `cmp [rcx+rax*4], edx`

*compare with the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1467 <Search.Search_Look+16>:    cmp    DWORD PTR [rcx+rax*4],edx
(gdb) x/4xb 0x7ff7f54e3010
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6                6                    * rip    0x7ff7f54e146a     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7f54e3010
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7f54e3000` and `rax` holds `4`. It calculates `rcx+rax*4` and gets `0x7ff7f54e3010`. That is the place that we call `Numbers+16`. `cmp` compares the memory at `[rcx+rax*4]`, which holds 60 (in hex `0x3c`), with `edx`, which holds 40 (in hex `0x28`). Secretly it subtracts: 60 − 40 = 20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f54e1467` and is now `0x7ff7f54e146a`. The instruction is 3 bytes long (`39 14 81`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f54e3010` (`Numbers+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 52 of 76, line 55: `je .Search_Done`

*found*

```text
(gdb) x/i $rip
=> 0x7ff7f54e146a <Search.Search_Look+19>:    je     0x7ff7f54e147a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6                6                    * rip    0x7ff7f54e146c     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f54e146a` and is now `0x7ff7f54e146c`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 76, line 56: `jl .Search_Right`

*the middle is too small*

```text
(gdb) x/i $rip
=> 0x7ff7f54e146c <Search.Search_Look+21>:    jl     0x7ff7f54e1474 <Search.Search_Right>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6                6                    * rip    0x7ff7f54e146e     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f54e146c` and is now `0x7ff7f54e146e`. The instruction is 2 bytes long (`7c 06`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 76, line 57: `lea r11d, [rax-1]`

*go on in the left half*

```text
(gdb) x/i $rip
=> 0x7ff7f54e146e <Search.Search_Look+23>:    lea    r11d,[rax-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6                6                    * rip    0x7ff7f54e1472     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                   * r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `4`. The result `3` goes into `r11d`.
- **Registers:**  `r11` was `0x5` and is now `0x3`. `rip` was `0x7ff7f54e146e` and is now `0x7ff7f54e1472`. The instruction is 4 bytes long (`44 8d 58 ff`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 76, line 58: `jmp .Search_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1472 <Search.Search_Look+27>:    jmp    0x7ff7f54e1457 <Search.Search_Look>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6                6                    * rip    0x7ff7f54e1457     <Search.Search_Look>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Search_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7f54e1472` and is now `0x7ff7f54e1457`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 76, line 49: `mov eax, -1`

*expect that it is not there*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1457 <Search.Search_Look>:    mov    eax,0xffffffff
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e145c     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `eax`. That fills 4 bytes. Before, `eax` held `4`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x4` and is now `0xffffffff`. `rip` was `0x7ff7f54e1457` and is now `0x7ff7f54e145c`. The instruction is 5 bytes long (`b8 ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 76, line 50: `cmp r10d, r11d`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff7f54e145c <Search.Search_Look+5>:    cmp    r10d,r11d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e145f     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `3`, with `r11d`, which holds `3`. Secretly it subtracts: 3 − 3 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f54e145c` and is now `0x7ff7f54e145f`. The instruction is 3 bytes long (`45 39 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 76, line 51: `jg .Search_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x7ff7f54e145f <Search.Search_Look+8>:    jg     0x7ff7f54e147a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e1461     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f54e145f` and is now `0x7ff7f54e1461`. The instruction is 2 bytes long (`7f 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 76, line 52: `lea eax, [r10+r11]`

*add both ends*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1461 <Search.Search_Look+10>:    lea    eax,[r10+r11*1]
(gdb) stepi
(gdb) info registers
* rax 0x6                6                      r8  0x6                6                    * rip    0x7ff7f54e1465     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r10` holds `3` and `r11` holds `3`. The result `6` goes into `eax`.
- **Registers:**  `rax` was `0xffffffff` and is now `0x6`. `rip` was `0x7ff7f54e1461` and is now `0x7ff7f54e1465`. The instruction is 4 bytes long (`43 8d 04 1a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 76, line 53: `shr eax, 1`

*the half is the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1465 <Search.Search_Look+14>:    shr    eax,1
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r8  0x6                6                    * rip    0x7ff7f54e1467     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `eax` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0110 before = 60000 0000 0000 0000 0000 0000 0000 0011 after = 3`
- **Registers:**  `rax` was `0x6` and is now `0x3`. `rip` was `0x7ff7f54e1465` and is now `0x7ff7f54e1467`. The instruction is 2 bytes long (`d1 e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 76, line 54: `cmp [rcx+rax*4], edx`

*compare with the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1467 <Search.Search_Look+16>:    cmp    DWORD PTR [rcx+rax*4],edx
(gdb) x/4xb 0x7ff7f54e300c
0x7ff7f54e300c <__data_start__+12>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x6                6                    * rip    0x7ff7f54e146a     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7f54e300c
0x7ff7f54e300c <__data_start__+12>:    0x32    0x00    0x00    0x00
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7f54e3000` and `rax` holds `3`. It calculates `rcx+rax*4` and gets `0x7ff7f54e300c`. That is the place that we call `Numbers+12`. `cmp` compares the memory at `[rcx+rax*4]`, which holds 50 (in hex `0x32`), with `edx`, which holds 40 (in hex `0x28`). Secretly it subtracts: 50 − 40 = 10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f54e1467` and is now `0x7ff7f54e146a`. The instruction is 3 bytes long (`39 14 81`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f54e300c` (`Numbers+12`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 62 of 76, line 55: `je .Search_Done`

*found*

```text
(gdb) x/i $rip
=> 0x7ff7f54e146a <Search.Search_Look+19>:    je     0x7ff7f54e147a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x6                6                    * rip    0x7ff7f54e146c     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f54e146a` and is now `0x7ff7f54e146c`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 76, line 56: `jl .Search_Right`

*the middle is too small*

```text
(gdb) x/i $rip
=> 0x7ff7f54e146c <Search.Search_Look+21>:    jl     0x7ff7f54e1474 <Search.Search_Right>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x6                6                    * rip    0x7ff7f54e146e     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f54e146c` and is now `0x7ff7f54e146e`. The instruction is 2 bytes long (`7c 06`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 76, line 57: `lea r11d, [rax-1]`

*go on in the left half*

```text
(gdb) x/i $rip
=> 0x7ff7f54e146e <Search.Search_Look+23>:    lea    r11d,[rax-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x6                6                    * rip    0x7ff7f54e1472     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                   * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `3`. The result `2` goes into `r11d`.
- **Registers:**  `r11` was `0x3` and is now `0x2`. `rip` was `0x7ff7f54e146e` and is now `0x7ff7f54e1472`. The instruction is 4 bytes long (`44 8d 58 ff`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 76, line 58: `jmp .Search_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1472 <Search.Search_Look+27>:    jmp    0x7ff7f54e1457 <Search.Search_Look>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x6                6                    * rip    0x7ff7f54e1457     <Search.Search_Look>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Search_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7f54e1472` and is now `0x7ff7f54e1457`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 76, line 49: `mov eax, -1`

*expect that it is not there*

```text
(gdb) x/i $rip
=> 0x7ff7f54e1457 <Search.Search_Look>:    mov    eax,0xffffffff
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e145c     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `eax`. That fills 4 bytes. Before, `eax` held `3`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x3` and is now `0xffffffff`. `rip` was `0x7ff7f54e1457` and is now `0x7ff7f54e145c`. The instruction is 5 bytes long (`b8 ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 76, line 50: `cmp r10d, r11d`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff7f54e145c <Search.Search_Look+5>:    cmp    r10d,r11d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e145f     <Search.Search_Look…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `3`, with `r11d`, which holds `2`. Secretly it subtracts: 3 − 2 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f54e145c` and is now `0x7ff7f54e145f`. The instruction is 3 bytes long (`45 39 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 76, line 51: `jg .Search_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x7ff7f54e145f <Search.Search_Look+8>:    jg     0x7ff7f54e147a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e147a     <Search.Search_Done>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f54e14c1    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000003c    0x0000000000000004
0x5ffe78:    0x0000000000103858    0x0000000000000001
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Search_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7f54e145f` and is now `0x7ff7f54e147a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 76, line 63: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7f54e147a <Search.Search_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e14c1     <main+70>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7f54e3000     140702949191680        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000003c
0x5ffe70:    0x0000000000000004    0x0000000000103858
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7f54e14c1`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7f54e147a` and is now `0x7ff7f54e14c1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `c1 14 4e f5 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 70 of 76, line 88: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14c1 <main+70>:    lea    rcx,[rip+0x1b50]        # 0x7ff7f54e3018 <Text>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e14c8     <main+77>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7f54e3018     140702949191704        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000003c
0x5ffe70:    0x0000000000000004    0x0000000000103858
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7f54e3018` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ff7f54e3000` and is now `0x7ff7f54e3018`. `rip` was `0x7ff7f54e14c1` and is now `0x7ff7f54e14c8`. The instruction is 7 bytes long (`48 8d 0d 50 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 76, line 89: `mov edx, 40`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14c8 <main+77>:    mov    edx,0x28
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x6                6                    * rip    0x7ff7f54e14cd     <main+82>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7f54e3018     140702949191704        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000003c
0x5ffe70:    0x0000000000000004    0x0000000000103858
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `edx`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7f54e14c8` and is now `0x7ff7f54e14cd`. The instruction is 5 bytes long (`ba 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 76, line 90: `mov r8d, eax`

*load the index*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14cd <main+82>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295           * r8  0xffffffff         4294967295           * rip    0x7ff7f54e14d0     <main+85>
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7f54e3018     140702949191704        r10 0x3                3                      cs     0x33               51
  rdx 0x28               40                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000003c
0x5ffe70:    0x0000000000000004    0x0000000000103858
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `0xffffffff` (with a sign that is -1). Before, `r8d` held `6`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x6` and is now `0xffffffff`. `rip` was `0x7ff7f54e14cd` and is now `0x7ff7f54e14d0`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 76, line 91: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14d0 <main+85>:    call   0x7ff7f54e2620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f54e14d5     <main.main_Pop_Regi…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000028
0x5ffe70:    0x00000000ffffffff    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xffffffff` and is now `0xd`. `rcx` was `0x7ff7f54e3018` and is now `0x5ffdb0`. `rdx` was `0x28` and is now `0x10000`. `r8` was `0xffffffff` and is now `0x7ffffffffffffffc`. `r10` was `0x3` and is now `0x5ffa7f`. `r11` was `0x2` and is now `0x5ffcb0`. `rip` was `0x7ff7f54e14d0` and is now `0x7ff7f54e14d5`. The instruction is 5 bytes long (`e8 4b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 76, line 93: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14d5 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f54e14d7     <main.main_Pop_Regi…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000028
0x5ffe70:    0x00000000ffffffff    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7f54e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rip` was `0x7ff7f54e14d5` and is now `0x7ff7f54e14d7`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 76, line 94: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14d7 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f54e14db     <main.main_Pop_Regi…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7f54e10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7f54e14e0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff7f54e14d7` and is now `0x7ff7f54e14db`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 76 of 76, line 95: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7f54e14db <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f54e10c9     <__tmainCRTStartup+…
  rbx 0x7ff7f54e7040     140702949208128        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0xfdf60            1040224                es     0x2b               43
  rbp 0x7ff7f54e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0xfdee0            1040096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7f54e14e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/38xb 0x7ff7f54e3000
0x7ff7f54e3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7f54e3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x7ff7f54e3010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7f54e3018 <Text>:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x7ff7f54e3020 <Text+8>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7f54e10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7f54e14db` and is now `0x7ff7f54e10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 4e f5 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `insertion.asm`: the source code

```nasm
;
; FILE: insertion.asm
;
; DESCRIPTION:
; Sorts like a hand of cards.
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
Form:
  db        "%d ", 0                                            ; one number
Numbers:
  dd        50, 20, 80, 10, 60, 30                              ; six numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows all numbers of a list in one line.
;
; @details It ends the line, too.
;
; @param   rcx  address of the list
; @param   edx  how many numbers
; @retval  None
;
Show_List:
.Show_List_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  mov       r12d, edx                                           ; keep the count
  mov       r13d, 0                                             ; begin with number 0
.Show_List_Next:
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rbx+r13*4]                                    ; load one number
  call      printf                                              ; show it
  inc       r13d                                                ; go to the next one
  cmp       r13d, r12d                                          ; compare with the count
  jl        .Show_List_Next                                     ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_List_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts one number at its place among the numbers before it.
;
; @details Larger numbers move one place back.
;
; @param   rcx  address of the list
; @param   edx  index of the number
; @retval  None
;
Put_In:
.Put_In_Start:
  mov       r10d, edx                                           ; begin at its own place
  mov       eax, [rcx+r10*4]                                    ; take the number out
.Put_In_Look:
  cmp       r10d, 0                                             ; is this the front?
  je        .Put_In_Store                                       ; yes, put it here
  mov       r11d, [rcx+r10*4-4]                                 ; load the one before
  cmp       r11d, eax                                           ; is it larger?
  jle       .Put_In_Store                                       ; no, put the number here
  mov       [rcx+r10*4], r11d                                   ; move it one place back
  dec       r10d                                                ; go one place forward
  jmp       .Put_In_Look                                        ; look again
.Put_In_Store:
  mov       [rcx+r10*4], eax                                    ; put the number down
  ret                                                           ; return to caller

;
; @brief   Sorts six numbers and shows every round.
;
; @details In front of number r14d everything is sorted already.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r14d, 1                                             ; one card alone is always sorted
.main_Next:
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, r14d                                           ; load the number of the card
  call      Put_In                                              ; put it at its place
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 6                                              ; load the count
  call      Show_List                                           ; show it
  inc       r14d                                                ; go to the next card
  cmp       r14d, 6                                             ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                     | **What it does**                                             |
| -------- | ---------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`              | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern putchar`             | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 23       | `section .data`              | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 24       | `Form:`                      | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 25       | `db "%d ", 0`                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 26       | `Numbers:`                   | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 27       | `dd 50, 20, 80, 10, 60, 30`  | It writes 6 numbers into memory. `dd` means 4 bytes for each number. |
| 33       | `section .text`              | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `Show_List:`                 | The function `Show_List` begins here. What it does: Shows all numbers of a list in one line. |
| 45       | `.Show_List_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_List_Push_Registers`. |
| 46       | `push rbx`                   | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `push r12`                   | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `push r13`                   | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 49       | `sub rsp, 32`                | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 50       | `mov rbx, rcx`               | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 51       | `mov r12d, edx`              | It copies the number in `edx` into `r12d`. `edx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 52       | `mov r13d, 0`                | It puts the number 0 into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 53       | `.Show_List_Next:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_List_Next`. |
| 54       | `lea rcx, [Form]`            | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `mov edx, [rbx+r13*4]`       | It goes to the memory at the address in `rbx` plus `r13` times 4, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 56       | `call printf`                | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 57       | `inc r13d`                   | It adds 1 to `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 58       | `cmp r13d, r12d`             | It compares the number in `r13d` (4 bytes) with the number in `r12d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 59       | `jl .Show_List_Next`         | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Show_List_Next`. If no, it simply goes on with the next line. |
| 60       | `mov ecx, 10`                | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 61       | `call putchar`               | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 62       | `.Show_List_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_List_Pop_Registers`. |
| 63       | `add rsp, 32`                | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 64       | `pop r13`                    | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 65       | `pop r12`                    | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 66       | `pop rbx`                    | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 67       | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 78       | `Put_In:`                    | The function `Put_In` begins here. What it does: Puts one number at its place among the numbers before it. |
| 79       | `.Put_In_Start:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_In_Start`. |
| 80       | `mov r10d, edx`              | It copies the number in `edx` into `r10d`. `edx` keeps its number, the old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 81       | `mov eax, [rcx+r10*4]`       | It goes to the memory at the address in `rcx` plus `r10` times 4, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 82       | `.Put_In_Look:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_In_Look`. |
| 83       | `cmp r10d, 0`                | It compares the number in `r10d` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 84       | `je .Put_In_Store`           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Put_In_Store`. If no, it simply goes on with the next line. |
| 85       | `mov r11d, [rcx+r10*4-4]`    | It goes to the memory at the address in `rcx` plus `r10` times 4 minus 4, reads 4 bytes and copies them into `r11d`. The memory keeps its number. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 86       | `cmp r11d, eax`              | It compares the number in `r11d` (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 87       | `jle .Put_In_Store`          | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.Put_In_Store`. If no, it simply goes on with the next line. |
| 88       | `mov [rcx+r10*4], r11d`      | It copies the number in `r11d` into the memory at the address in `rcx` plus `r10` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 89       | `dec r10d`                   | It subtracts 1 from `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 90       | `jmp .Put_In_Look`           | It jumps to `.Put_In_Look`, always, without a question. The program goes on there. No flag changes. |
| 91       | `.Put_In_Store:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_In_Store`. |
| 92       | `mov [rcx+r10*4], eax`       | It copies the number in `eax` into the memory at the address in `rcx` plus `r10` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 93       | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 103      | `main:`                      | The function `main` begins here. What it does: Sorts six numbers and shows every round. |
| 104      | `.main_Push_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 105      | `push r14`                   | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 106      | `sub rsp, 32`                | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 107      | `mov r14d, 1`                | It puts the number 1 into `r14d`. The old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 108      | `.main_Next:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 109      | `lea rcx, [Numbers]`         | It works out the address of `Numbers` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 110      | `mov edx, r14d`              | It copies the number in `r14d` into `edx`. `r14d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 111      | `call Put_In`                | It calls the function `Put_In`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Put_In`. When `Put_In` is done, its `ret` comes back to the next line. What `Put_In` does: Puts one number at its place among the numbers before it. |
| 112      | `lea rcx, [Numbers]`         | It works out the address of `Numbers` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 113      | `mov edx, 6`                 | It puts the number 6 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 114      | `call Show_List`             | It calls the function `Show_List`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_List`. When `Show_List` is done, its `ret` comes back to the next line. What `Show_List` does: Shows all numbers of a list in one line. |
| 115      | `inc r14d`                   | It adds 1 to `r14d` (4 bytes). Writing to `r14d` sets the upper half of `r14` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 116      | `cmp r14d, 6`                | It compares the number in `r14d` (4 bytes) with the number 6. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 117      | `jl .main_Next`              | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 118      | `.main_Pop_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 119      | `xor eax, eax`               | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 120      | `add rsp, 32`                | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 121      | `pop r14`                    | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 122      | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `insertion` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK057
PS> nasm -f win64 insertion.asm
PS> gcc insertion.obj -o insertion.exe
PS> gdb -q .\insertion.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6bf3414b6 in main ()
(gdb) x/i $rip
=> 0x7ff6bf3414b6 <main>:    push   r14
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 57 insertion
```

#### Step 1 of 405, line 105: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414b6 <main>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf347170     140697746567536        r8  0x677290           6779536              * rip    0x7ff6bf3414b8     <main+2>
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1e78bb1192       130874544530           cs     0x33               51
  rdx 0x66df80           6741888                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6bf341500
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6bf3414b6` and is now `0x7ff6bf3414b8`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 405, line 106: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414b8 <main+2>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf347170     140697746567536        r8  0x677290           6779536              * rip    0x7ff6bf3414bc     <main+6>
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1e78bb1192       130874544530           cs     0x33               51
  rdx 0x66df80           6741888                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff6bf3414b8` and is now `0x7ff6bf3414bc`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 405, line 107: `mov r14d, 1`

*one card alone is always sorted*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414bc <main+6>:    mov    r14d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf347170     140697746567536        r8  0x677290           6779536              * rip    0x7ff6bf3414c2     <main.main_Next>
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1e78bb1192       130874544530           cs     0x33               51
  rdx 0x66df80           6741888                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s… * r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `1` into `r14d`. That fills 4 bytes. Before, `r14d` held `0`. That old number is gone now. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x0` and is now `0x1`. `rip` was `0x7ff6bf3414bc` and is now `0x7ff6bf3414c2`. The instruction is 6 bytes long (`41 be 01 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 405, line 109: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414c2 <main.main_Next>:    lea    rcx,[rip+0x1b3b]        # 0x7ff6bf343004 <Numbers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf347170     140697746567536        r8  0x677290           6779536              * rip    0x7ff6bf3414c9     <main.main_Next+7>
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x206              [ PF IF ]
* rcx 0x7ff6bf343004     140697746550788        r10 0x1e78bb1192       130874544530           cs     0x33               51
  rdx 0x66df80           6741888                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343004` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6bf343004`. `rip` was `0x7ff6bf3414c2` and is now `0x7ff6bf3414c9`. The instruction is 7 bytes long (`48 8d 0d 3b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 405, line 110: `mov edx, r14d`

*load the number of the card*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414c9 <main.main_Next+7>:    mov    edx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf347170     140697746567536        r8  0x677290           6779536              * rip    0x7ff6bf3414cc     <main.main_Next+10>
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x206              [ PF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x1e78bb1192       130874544530           cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `r14d` into `edx`. The number is `1`. Before, `edx` held `0x66df80`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x66df80` and is now `0x1`. `rip` was `0x7ff6bf3414c9` and is now `0x7ff6bf3414cc`. The instruction is 3 bytes long (`44 89 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 405, line 111: `call Put_In`

*put it at its place*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414cc <main.main_Next+10>:    call   0x7ff6bf341491 <Put_In.Put_In_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf347170     140697746567536        r8  0x677290           6779536              * rip    0x7ff6bf341491     <Put_In.Put_In_Star…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x206              [ PF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x1e78bb1192       130874544530           cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6bf3414d1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put_In`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6bf3414cc` and is now `0x7ff6bf341491`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `d1 14 34 bf f6 7f 00 00`. As a number that is `0x7ff6bf3414d1`.

#### Step 7 of 405, line 80: `mov r10d, edx`

*begin at its own place*

```text
(gdb) x/i $rip
=> 0x7ff6bf341491 <Put_In.Put_In_Start>:    mov    r10d,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bf347170     140697746567536        r8  0x677290           6779536              * rip    0x7ff6bf341494     <Put_In.Put_In_Star…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x206              [ PF IF ]
  rcx 0x7ff6bf343004     140697746550788      * r10 0x1                1                      cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `edx` into `r10d`. The number is `1`. Before, `r10d` held `0x78bb1192`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x1e78bb1192` and is now `0x1`. `rip` was `0x7ff6bf341491` and is now `0x7ff6bf341494`. The instruction is 3 bytes long (`41 89 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 405, line 81: `mov eax, [rcx+r10*4]`

*take the number out*

```text
(gdb) x/i $rip
=> 0x7ff6bf341494 <Put_In.Put_In_Start+3>:    mov    eax,DWORD PTR [rcx+r10*4]
(gdb) x/4xb 0x7ff6bf343008
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf341498     <Put_In.Put_In_Look>
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x206              [ PF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x1                1                      cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/4xb 0x7ff6bf343008
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff6bf343004` and `r10` holds `1`. It calculates `rcx+r10*4` and gets `0x7ff6bf343008`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rcx+r10*4]` into `eax`. The number is 20 (in hex `0x14`). Before, `eax` held `0xbf347170`. That old number is gone now. The memory at `[rcx+r10*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6bf347170` and is now `0x14`. `rip` was `0x7ff6bf341494` and is now `0x7ff6bf341498`. The instruction is 4 bytes long (`42 8b 04 91`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343008` (`Numbers+4`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 9 of 405, line 83: `cmp r10d, 0`

*is this the front?*

```text
(gdb) x/i $rip
=> 0x7ff6bf341498 <Put_In.Put_In_Look>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf34149c     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728              * eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x1                1                      cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r10d`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341498` and is now `0x7ff6bf34149c`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 405, line 84: `je .Put_In_Store`

*yes, put it here*

```text
(gdb) x/i $rip
=> 0x7ff6bf34149c <Put_In.Put_In_Look+4>:    je     0x7ff6bf3414b1 <Put_In.Put_In_Store>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf34149e     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x1                1                      cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6bf34149c` and is now `0x7ff6bf34149e`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 405, line 85: `mov r11d, [rcx+r10*4-4]`

*load the one before*

```text
(gdb) x/i $rip
=> 0x7ff6bf34149e <Put_In.Put_In_Look+6>:    mov    r11d,DWORD PTR [rcx+r10*4-0x4]
(gdb) x/4xb 0x7ff6bf343004
0x7ff6bf343004 <Numbers>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf3414a3     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x1                1                      cs     0x33               51
  rdx 0x1                1                    * r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/4xb 0x7ff6bf343004
0x7ff6bf343004 <Numbers>:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff6bf343004` and `r10` holds `1`. It calculates `rcx+r10*4-0x4` and gets `0x7ff6bf343004`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rcx+r10*4-4]` into `r11d`. The number is 50 (in hex `0x32`). Before, `r11d` held `0x5ffe88`. That old number is gone now. The memory at `[rcx+r10*4-4]` still holds its number, because `mov` only copies. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x5ffe88` and is now `0x32`. `rip` was `0x7ff6bf34149e` and is now `0x7ff6bf3414a3`. The instruction is 5 bytes long (`46 8b 5c 91 fc`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343004` (`Numbers`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 12 of 405, line 86: `cmp r11d, eax`

*is it larger?*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414a3 <Put_In.Put_In_Look+11>:    cmp    r11d,eax
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf3414a6     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728              * eflags 0x216              [ PF AF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x1                1                      cs     0x33               51
  rdx 0x1                1                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r11d`, which holds 50 (in hex `0x32`), with `eax`, which holds 20 (in hex `0x14`). Secretly it subtracts: 50 − 20 = 30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf3414a3` and is now `0x7ff6bf3414a6`. The instruction is 3 bytes long (`41 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 405, line 87: `jle .Put_In_Store`

*no, put the number here*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414a6 <Put_In.Put_In_Look+14>:    jle    0x7ff6bf3414b1 <Put_In.Put_In_Store>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf3414a8     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x216              [ PF AF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x1                1                      cs     0x33               51
  rdx 0x1                1                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6bf3414a6` and is now `0x7ff6bf3414a8`. The instruction is 2 bytes long (`7e 09`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 405, line 88: `mov [rcx+r10*4], r11d`

*move it one place back*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414a8 <Put_In.Put_In_Look+16>:    mov    DWORD PTR [rcx+r10*4],r11d
(gdb) x/4xb 0x7ff6bf343008
0x7ff6bf343008 <Numbers+4>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf3414ac     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x216              [ PF AF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x1                1                      cs     0x33               51
  rdx 0x1                1                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/4xb 0x7ff6bf343008
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff6bf343004` and `r10` holds `1`. It calculates `rcx+r10*4` and gets `0x7ff6bf343008`. That is the place that we call `Numbers+4`. It copies 4 bytes from `r11d` into the memory at `[rcx+r10*4]`. The number is 50 (in hex `0x32`). Before, the memory at `[rcx+r10*4]` held 20 (in hex `0x14`). That old number is gone now. `r11d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6bf3414a8` and is now `0x7ff6bf3414ac`. The instruction is 4 bytes long (`46 89 1c 91`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6bf343008` (`Numbers+4`) were `14 00 00 00` and are now `32 00 00 00`. The lowest byte stands first. As a number that is 50 (in hex `0x32`).

#### Step 15 of 405, line 89: `dec r10d`

*go one place forward*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414ac <Put_In.Put_In_Look+20>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf3414af     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6bf343004     140697746550788      * r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r10d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r10` was `0x1` and is now `0x0`. `rip` was `0x7ff6bf3414ac` and is now `0x7ff6bf3414af`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 405, line 90: `jmp .Put_In_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414af <Put_In.Put_In_Look+23>:    jmp    0x7ff6bf341498 <Put_In.Put_In_Look>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf341498     <Put_In.Put_In_Look>
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** This jump asks nothing. It always goes to `.Put_In_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6bf3414af` and is now `0x7ff6bf341498`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 405, line 83: `cmp r10d, 0`

*is this the front?*

```text
(gdb) x/i $rip
=> 0x7ff6bf341498 <Put_In.Put_In_Look>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf34149c     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r10d`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341498` and is now `0x7ff6bf34149c`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 405, line 84: `je .Put_In_Store`

*yes, put it here*

```text
(gdb) x/i $rip
=> 0x7ff6bf34149c <Put_In.Put_In_Look+4>:    je     0x7ff6bf3414b1 <Put_In.Put_In_Store>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf3414b1     <Put_In.Put_In_Stor…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Put_In_Store`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6bf34149c` and is now `0x7ff6bf3414b1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 405, line 92: `mov [rcx+r10*4], eax`

*put the number down*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414b1 <Put_In.Put_In_Store>:    mov    DWORD PTR [rcx+r10*4],eax
(gdb) x/4xb 0x7ff6bf343004
0x7ff6bf343004 <Numbers>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf3414b5     <Put_In.Put_In_Stor…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/4xb 0x7ff6bf343004
0x7ff6bf343004 <Numbers>:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff6bf343004` and `r10` holds `0`. It calculates `rcx+r10*4` and gets `0x7ff6bf343004`. That is the place that we call `Numbers`. It copies 4 bytes from `eax` into the memory at `[rcx+r10*4]`. The number is 20 (in hex `0x14`). Before, the memory at `[rcx+r10*4]` held 50 (in hex `0x32`). That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6bf3414b1` and is now `0x7ff6bf3414b5`. The instruction is 4 bytes long (`42 89 04 91`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6bf343004` (`Numbers`) were `32 00 00 00` and are now `14 00 00 00`. The lowest byte stands first. As a number that is 20 (in hex `0x14`).

#### Step 20 of 405, line 93: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414b5 <Put_In.Put_In_Store+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf3414d1     <main.main_Next+15>
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6bf3414d1`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6bf3414b5` and is now `0x7ff6bf3414d1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `d1 14 34 bf f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 21 of 405, line 112: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414d1 <main.main_Next+15>:    lea    rcx,[rip+0x1b2c]        # 0x7ff6bf343004 <Numbers>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf3414d8     <main.main_Next+22>
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343004` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rip` was `0x7ff6bf3414d1` and is now `0x7ff6bf3414d8`. The instruction is 7 bytes long (`48 8d 0d 2c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 405, line 113: `mov edx, 6`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414d8 <main.main_Next+22>:    mov    edx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf3414dd     <main.main_Next+27>
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
* rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `6` into `edx`. That fills 4 bytes. Before, `edx` held `1`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x1` and is now `0x6`. `rip` was `0x7ff6bf3414d8` and is now `0x7ff6bf3414dd`. The instruction is 5 bytes long (`ba 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 405, line 114: `call Show_List`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414dd <main.main_Next+27>:    call   0x7ff6bf341450 <Show_List.Show_List_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf341450     <Show_List.Show_Lis…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414e2    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6bf3414e2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_List`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6bf3414dd` and is now `0x7ff6bf341450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `e2 14 34 bf f6 7f 00 00`. As a number that is `0x7ff6bf3414e2`.

#### Step 24 of 405, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf341450 <Show_List.Show_List_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf341451     <Show_List.Show_Lis…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff6bf347040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff6bf341450` and is now `0x7ff6bf341451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 34 bf f6 7f 00 00`. As a number that is `0x7ff6bf347040`.

#### Step 25 of 405, line 47: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf341451 <Show_List.Show_List_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf341453     <Show_List.Show_Lis…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff6bf347040
0x5ffe58:    0x00007ff6bf3414e2    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6bf341451` and is now `0x7ff6bf341453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 26 of 405, line 48: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf341453 <Show_List.Show_List_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf341455     <Show_List.Show_Lis…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 6741888 (in hex `0x66df80`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff6bf341453` and is now `0x7ff6bf341455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `80 df 66 00 00 00 00 00`. As a number that is 6741888 (in hex `0x66df80`).

#### Step 27 of 405, line 49: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf341455 <Show_List.Show_List_Push_Registers+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf341459     <Show_List.Show_Lis…
  rbx 0x7ff6bf347040     140697746567232        r9  0x6738b8           6764728              * eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff6bf341455` and is now `0x7ff6bf341459`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 405, line 50: `mov rbx, rcx`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff6bf341459 <Show_List.Show_List_Push_Registers+9>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf34145c     <Show_List.Show_Lis…
* rbx 0x7ff6bf343004     140697746550788        r9  0x6738b8           6764728                eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is `0x7ff6bf343004`. Before, `rbx` held `0x7ff6bf347040`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff6bf347040` and is now `0x7ff6bf343004`. `rip` was `0x7ff6bf341459` and is now `0x7ff6bf34145c`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 405, line 51: `mov r12d, edx`

*keep the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf34145c <Show_List.Show_List_Push_Registers+12>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf34145f     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x6738b8           6764728                eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                    * r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is `6`. Before, `r12d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x6`. `rip` was `0x7ff6bf34145c` and is now `0x7ff6bf34145f`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 405, line 52: `mov r13d, 0`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x7ff6bf34145f <Show_List.Show_List_Push_Registers+15>:    mov    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf341465     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x6738b8           6764728                eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x0                0                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `0` into `r13d`. That fills 4 bytes. Before, `r13d` held `0x66df80`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x66df80` and is now `0x0`. `rip` was `0x7ff6bf34145f` and is now `0x7ff6bf341465`. The instruction is 6 bytes long (`41 bd 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 405, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff6bf343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf34146c     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x6738b8           6764728                eflags 0x202              [ IF ]
* rcx 0x7ff6bf343000     140697746550784        r10 0x0                0                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x7ff6bf343004` and is now `0x7ff6bf343000`. `rip` was `0x7ff6bf341465` and is now `0x7ff6bf34146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 405, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff6bf34146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff6bf343004
0x7ff6bf343004 <Numbers>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x677290           6779536              * rip    0x7ff6bf341470     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x6738b8           6764728                eflags 0x202              [ IF ]
  rcx 0x7ff6bf343000     140697746550784        r10 0x0                0                      cs     0x33               51
* rdx 0x14               20                     r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/4xb 0x7ff6bf343004
0x7ff6bf343004 <Numbers>:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6bf343004` and `r13` holds `0`. It calculates `rbx+r13*4` and gets `0x7ff6bf343004`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 20 (in hex `0x14`). Before, `edx` held `6`. That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6` and is now `0x14`. `rip` was `0x7ff6bf34146c` and is now `0x7ff6bf341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343004` (`Numbers`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 33 of 405, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf341470 <Show_List.Show_List_Next+11>:    call   0x7ff6bf342640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341475     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x0000000000677290    0x00000000006738b8
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x14` and is now `0x3`. `rcx` was `0x7ff6bf343000` and is now `0x5ffd70`. `rdx` was `0x14` and is now `0x10000`. `r8` was `0x677290` and is now `0x7ffffffffffffffc`. `r9` was `0x6738b8` and is now `0x2042`. `r10` was `0x0` and is now `0x1`. `r11` was `0x32` and is now `0x5ffc70`. `rip` was `0x7ff6bf341470` and is now `0x7ff6bf341475`. The instruction is 5 bytes long (`e8 cb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 405, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff6bf341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341478     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd70           6290800                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x0000000000677290    0x00000000006738b8
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x7ff6bf341475` and is now `0x7ff6bf341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 405, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x0000000000677290    0x00000000006738b8
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `1`, with `r12d`, which holds `6`. Secretly it subtracts: 1 − 6 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341478` and is now `0x7ff6bf34147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 405, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147b <Show_List.Show_List_Next+22>:    jl     0x7ff6bf341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341465     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x0000000000677290    0x00000000006738b8
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6bf34147b` and is now `0x7ff6bf341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 405, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff6bf343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34146c     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff6bf343000     140697746550784        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x0000000000677290    0x00000000006738b8
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff6bf343000`. `rip` was `0x7ff6bf341465` and is now `0x7ff6bf34146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 405, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff6bf34146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff6bf343008
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341470     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6bf343000     140697746550784        r10 0x1                1                      cs     0x33               51
* rdx 0x32               50                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x0000000000677290    0x00000000006738b8
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/4xb 0x7ff6bf343008
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6bf343004` and `r13` holds `1`. It calculates `rbx+r13*4` and gets `0x7ff6bf343008`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 50 (in hex `0x32`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x32`. `rip` was `0x7ff6bf34146c` and is now `0x7ff6bf341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343008` (`Numbers+4`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 39 of 405, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf341470 <Show_List.Show_List_Next+11>:    call   0x7ff6bf342640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341475     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6bf343000` and is now `0x5ffd70`. `rdx` was `0x32` and is now `0x10000`. `r10` was `0x1` and is now `0x5ffa3e`. `rip` was `0x7ff6bf341470` and is now `0x7ff6bf341475`. The instruction is 5 bytes long (`e8 cb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 405, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff6bf341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341478     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x7ff6bf341475` and is now `0x7ff6bf341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 405, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `2`, with `r12d`, which holds `6`. Secretly it subtracts: 2 − 6 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341478` and is now `0x7ff6bf34147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 405, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147b <Show_List.Show_List_Next+22>:    jl     0x7ff6bf341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341465     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6bf34147b` and is now `0x7ff6bf341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 405, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff6bf343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34146c     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff6bf343000`. `rip` was `0x7ff6bf341465` and is now `0x7ff6bf34146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 405, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff6bf34146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff6bf34300c
0x7ff6bf34300c <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341470     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x50               80                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/4xb 0x7ff6bf34300c
0x7ff6bf34300c <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6bf343004` and `r13` holds `2`. It calculates `rbx+r13*4` and gets `0x7ff6bf34300c`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 80 (in hex `0x50`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x50`. `rip` was `0x7ff6bf34146c` and is now `0x7ff6bf341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf34300c` (`Numbers+8`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 45 of 405, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf341470 <Show_List.Show_List_Next+11>:    call   0x7ff6bf342640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341475     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6bf343000` and is now `0x5ffd70`. `rdx` was `0x50` and is now `0x10000`. `rip` was `0x7ff6bf341470` and is now `0x7ff6bf341475`. The instruction is 5 bytes long (`e8 cb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 405, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff6bf341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341478     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r13` was `0x2` and is now `0x3`. `rip` was `0x7ff6bf341475` and is now `0x7ff6bf341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 405, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `3`, with `r12d`, which holds `6`. Secretly it subtracts: 3 − 6 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341478` and is now `0x7ff6bf34147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 405, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147b <Show_List.Show_List_Next+22>:    jl     0x7ff6bf341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341465     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6bf34147b` and is now `0x7ff6bf341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 405, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff6bf343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34146c     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff6bf343000`. `rip` was `0x7ff6bf341465` and is now `0x7ff6bf34146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 405, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff6bf34146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff6bf343010
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341470     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0xa                10                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/4xb 0x7ff6bf343010
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6bf343004` and `r13` holds `3`. It calculates `rbx+r13*4` and gets `0x7ff6bf343010`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 10 (in hex `0xa`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xa`. `rip` was `0x7ff6bf34146c` and is now `0x7ff6bf341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343010` (`Numbers+12`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 51 of 405, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf341470 <Show_List.Show_List_Next+11>:    call   0x7ff6bf342640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341475     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6bf343000` and is now `0x5ffd70`. `rdx` was `0xa` and is now `0x10000`. `rip` was `0x7ff6bf341470` and is now `0x7ff6bf341475`. The instruction is 5 bytes long (`e8 cb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 405, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff6bf341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341478     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r13` was `0x3` and is now `0x4`. `rip` was `0x7ff6bf341475` and is now `0x7ff6bf341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 405, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `4`, with `r12d`, which holds `6`. Secretly it subtracts: 4 − 6 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341478` and is now `0x7ff6bf34147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 405, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147b <Show_List.Show_List_Next+22>:    jl     0x7ff6bf341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341465     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6bf34147b` and is now `0x7ff6bf341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 405, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff6bf343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34146c     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff6bf343000`. `rip` was `0x7ff6bf341465` and is now `0x7ff6bf34146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 405, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff6bf34146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff6bf343014
0x7ff6bf343014 <Numbers+16>:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341470     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x3c               60                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/4xb 0x7ff6bf343014
0x7ff6bf343014 <Numbers+16>:    0x3c    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6bf343004` and `r13` holds `4`. It calculates `rbx+r13*4` and gets `0x7ff6bf343014`. That is the place that we call `Numbers+16`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 60 (in hex `0x3c`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3c`. `rip` was `0x7ff6bf34146c` and is now `0x7ff6bf341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343014` (`Numbers+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 57 of 405, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf341470 <Show_List.Show_List_Next+11>:    call   0x7ff6bf342640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341475     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6bf343000` and is now `0x5ffd70`. `rdx` was `0x3c` and is now `0x10000`. `rip` was `0x7ff6bf341470` and is now `0x7ff6bf341475`. The instruction is 5 bytes long (`e8 cb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 405, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff6bf341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341478     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x5                5                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `r13` was `0x4` and is now `0x5`. `rip` was `0x7ff6bf341475` and is now `0x7ff6bf341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 405, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `5`, with `r12d`, which holds `6`. Secretly it subtracts: 5 − 6 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341478` and is now `0x7ff6bf34147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 405, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147b <Show_List.Show_List_Next+22>:    jl     0x7ff6bf341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341465     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6bf34147b` and is now `0x7ff6bf341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 405, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff6bf343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34146c     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff6bf343000`. `rip` was `0x7ff6bf341465` and is now `0x7ff6bf34146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 405, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff6bf34146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff6bf343018
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341470     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x1e               30                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/4xb 0x7ff6bf343018
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6bf343004` and `r13` holds `5`. It calculates `rbx+r13*4` and gets `0x7ff6bf343018`. That is the place that we call `Numbers+20`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 30 (in hex `0x1e`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1e`. `rip` was `0x7ff6bf34146c` and is now `0x7ff6bf341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343018` (`Numbers+20`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 63 of 405, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf341470 <Show_List.Show_List_Next+11>:    call   0x7ff6bf342640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341475     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6bf343000` and is now `0x5ffd70`. `rdx` was `0x1e` and is now `0x10000`. `rip` was `0x7ff6bf341470` and is now `0x7ff6bf341475`. The instruction is 5 bytes long (`e8 cb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 405, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff6bf341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341478     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x6                6                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `r13` was `0x5` and is now `0x6`. `rip` was `0x7ff6bf341475` and is now `0x7ff6bf341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 405, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `6`, with `r12d`, which holds `6`. Secretly it subtracts: 6 − 6 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341478` and is now `0x7ff6bf34147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 405, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147b <Show_List.Show_List_Next+22>:    jl     0x7ff6bf341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147d     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6bf34147b` and is now `0x7ff6bf34147d`. The instruction is 2 bytes long (`7c e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 405, line 60: `mov ecx, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147d <Show_List.Show_List_Next+24>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341482     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0xa                10                     r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd70`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0xa`. `rip` was `0x7ff6bf34147d` and is now `0x7ff6bf341482`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 405, line 61: `call putchar`

*end the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341482 <Show_List.Show_List_Next+29>:    call   0x7ff6bf3427d0 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341487     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788      * r9  0x1                1                    * eflags 0x202              [ IF ]
* rcx 0x5ffdd0           6290896              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0xa`. `rcx` was `0xa` and is now `0x5ffdd0`. `r9` was `0x2042` and is now `0x1`. `r10` was `0x5ffa3e` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff6bf341482` and is now `0x7ff6bf341487`. The instruction is 5 bytes long (`e8 49 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 69 of 405, line 63: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf341487 <Show_List.Show_List_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34148b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff6bf341487` and is now `0x7ff6bf34148b`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 70 of 405, line 64: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf34148b <Show_List.Show_List_Pop_Registers+4>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34148d     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff6bf347040
0x5ffe58:    0x00007ff6bf3414e2    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 6741888 (in hex `0x66df80`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe48`. `r13` was `0x6` and is now `0x66df80`. `rip` was `0x7ff6bf34148b` and is now `0x7ff6bf34148d`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `80 df 66 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 71 of 405, line 65: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf34148d <Show_List.Show_List_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34148f     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x6` and is now `0x1`. `rip` was `0x7ff6bf34148d` and is now `0x7ff6bf34148f`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 72 of 405, line 66: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf34148f <Show_List.Show_List_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341490     <Show_List.Show_Lis…
* rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414e2    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6bf347040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x7ff6bf343004` and is now `0x7ff6bf347040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6bf34148f` and is now `0x7ff6bf341490`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 34 bf f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 73 of 405, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6bf341490 <Show_List.Show_List_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414e2     <main.main_Next+32>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6bf3414e2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6bf341490` and is now `0x7ff6bf3414e2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `e2 14 34 bf f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 74 of 405, line 115: `inc r14d`

*go to the next card*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414e2 <main.main_Next+32>:    inc    r14d
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414e5     <main.main_Next+35>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s… * r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r14d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r14` was `0x1` and is now `0x2`. `rip` was `0x7ff6bf3414e2` and is now `0x7ff6bf3414e5`. The instruction is 3 bytes long (`41 ff c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 405, line 116: `cmp r14d, 6`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414e5 <main.main_Next+35>:    cmp    r14d,0x6
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414e9     <main.main_Next+39>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                    * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r14d`, which holds `2`, with the number `6`. Secretly it subtracts: 2 − 6 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf3414e5` and is now `0x7ff6bf3414e9`. The instruction is 4 bytes long (`41 83 fe 06`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 405, line 117: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414e9 <main.main_Next+39>:    jl     0x7ff6bf3414c2 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414c2     <main.main_Next>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6bf3414e9` and is now `0x7ff6bf3414c2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 405, line 109: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414c2 <main.main_Next>:    lea    rcx,[rip+0x1b3b]        # 0x7ff6bf343004 <Numbers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414c9     <main.main_Next+7>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff6bf343004     140697746550788        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343004` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rcx` was `0x5ffdd0` and is now `0x7ff6bf343004`. `rip` was `0x7ff6bf3414c2` and is now `0x7ff6bf3414c9`. The instruction is 7 bytes long (`48 8d 0d 3b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 405, line 110: `mov edx, r14d`

*load the number of the card*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414c9 <main.main_Next+7>:    mov    edx,r14d
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414cc     <main.main_Next+10>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
* rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `r14d` into `edx`. The number is `2`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r14d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff6bf3414c9` and is now `0x7ff6bf3414cc`. The instruction is 3 bytes long (`44 89 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 405, line 111: `call Put_In`

*put it at its place*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414cc <main.main_Next+10>:    call   0x7ff6bf341491 <Put_In.Put_In_Start>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341491     <Put_In.Put_In_Star…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6bf3414d1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put_In`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6bf3414cc` and is now `0x7ff6bf341491`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `d1 14 34 bf f6 7f 00 00`. As a number that is `0x7ff6bf3414d1`.

#### Step 80 of 405, line 80: `mov r10d, edx`

*begin at its own place*

```text
(gdb) x/i $rip
=> 0x7ff6bf341491 <Put_In.Put_In_Start>:    mov    r10d,edx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341494     <Put_In.Put_In_Star…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6bf343004     140697746550788      * r10 0x2                2                      cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `edx` into `r10d`. The number is `2`. Before, `r10d` held `0x15fe9e80`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x7ffd15fe9e80` and is now `0x2`. `rip` was `0x7ff6bf341491` and is now `0x7ff6bf341494`. The instruction is 3 bytes long (`41 89 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 405, line 81: `mov eax, [rcx+r10*4]`

*take the number out*

```text
(gdb) x/i $rip
=> 0x7ff6bf341494 <Put_In.Put_In_Start+3>:    mov    eax,DWORD PTR [rcx+r10*4]
(gdb) x/4xb 0x7ff6bf34300c
0x7ff6bf34300c <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341498     <Put_In.Put_In_Look>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/4xb 0x7ff6bf34300c
0x7ff6bf34300c <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff6bf343004` and `r10` holds `2`. It calculates `rcx+r10*4` and gets `0x7ff6bf34300c`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rcx+r10*4]` into `eax`. The number is 80 (in hex `0x50`). Before, `eax` held 10 (in hex `0xa`). That old number is gone now. The memory at `[rcx+r10*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xa` and is now `0x50`. `rip` was `0x7ff6bf341494` and is now `0x7ff6bf341498`. The instruction is 4 bytes long (`42 8b 04 91`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf34300c` (`Numbers+8`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 82 of 405, line 83: `cmp r10d, 0`

*is this the front?*

```text
(gdb) x/i $rip
=> 0x7ff6bf341498 <Put_In.Put_In_Look>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34149c     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r10d`, which holds `2`, with the number `0`. Secretly it subtracts: 2 − 0 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341498` and is now `0x7ff6bf34149c`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 405, line 84: `je .Put_In_Store`

*yes, put it here*

```text
(gdb) x/i $rip
=> 0x7ff6bf34149c <Put_In.Put_In_Look+4>:    je     0x7ff6bf3414b1 <Put_In.Put_In_Store>
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34149e     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6bf34149c` and is now `0x7ff6bf34149e`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 405, line 85: `mov r11d, [rcx+r10*4-4]`

*load the one before*

```text
(gdb) x/i $rip
=> 0x7ff6bf34149e <Put_In.Put_In_Look+6>:    mov    r11d,DWORD PTR [rcx+r10*4-0x4]
(gdb) x/4xb 0x7ff6bf343008
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414a3     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x2                2                    * r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/4xb 0x7ff6bf343008
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff6bf343004` and `r10` holds `2`. It calculates `rcx+r10*4-0x4` and gets `0x7ff6bf343008`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rcx+r10*4-4]` into `r11d`. The number is 50 (in hex `0x32`). Before, `r11d` held `0x5ffc70`. That old number is gone now. The memory at `[rcx+r10*4-4]` still holds its number, because `mov` only copies. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x5ffc70` and is now `0x32`. `rip` was `0x7ff6bf34149e` and is now `0x7ff6bf3414a3`. The instruction is 5 bytes long (`46 8b 5c 91 fc`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343008` (`Numbers+4`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 85 of 405, line 86: `cmp r11d, eax`

*is it larger?*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414a3 <Put_In.Put_In_Look+11>:    cmp    r11d,eax
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414a6     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                    * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x2                2                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r11d`, which holds 50 (in hex `0x32`), with `eax`, which holds 80 (in hex `0x50`). Secretly it subtracts: 50 − 80 = -30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf3414a3` and is now `0x7ff6bf3414a6`. The instruction is 3 bytes long (`41 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 405, line 87: `jle .Put_In_Store`

*no, put the number here*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414a6 <Put_In.Put_In_Look+14>:    jle    0x7ff6bf3414b1 <Put_In.Put_In_Store>
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414b1     <Put_In.Put_In_Stor…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x2                2                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Put_In_Store`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6bf3414a6` and is now `0x7ff6bf3414b1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 405, line 92: `mov [rcx+r10*4], eax`

*put the number down*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414b1 <Put_In.Put_In_Store>:    mov    DWORD PTR [rcx+r10*4],eax
(gdb) x/4xb 0x7ff6bf34300c
0x7ff6bf34300c <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414b5     <Put_In.Put_In_Stor…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x2                2                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/4xb 0x7ff6bf34300c
0x7ff6bf34300c <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff6bf343004` and `r10` holds `2`. It calculates `rcx+r10*4` and gets `0x7ff6bf34300c`. That is the place that we call `Numbers+8`. It copies 4 bytes from `eax` into the memory at `[rcx+r10*4]`. The number is 80 (in hex `0x50`). The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6bf3414b1` and is now `0x7ff6bf3414b5`. The instruction is 4 bytes long (`42 89 04 91`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6bf34300c` (`Numbers+8`): `50 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 88 of 405, line 93: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414b5 <Put_In.Put_In_Store+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414d1     <main.main_Next+15>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x2                2                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6bf3414d1`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6bf3414b5` and is now `0x7ff6bf3414d1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `d1 14 34 bf f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 89 of 405, line 112: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414d1 <main.main_Next+15>:    lea    rcx,[rip+0x1b2c]        # 0x7ff6bf343004 <Numbers>
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414d8     <main.main_Next+22>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x2                2                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343004` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rip` was `0x7ff6bf3414d1` and is now `0x7ff6bf3414d8`. The instruction is 7 bytes long (`48 8d 0d 2c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 405, line 113: `mov edx, 6`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414d8 <main.main_Next+22>:    mov    edx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414dd     <main.main_Next+27>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
* rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `6` into `edx`. That fills 4 bytes. Before, `edx` held `2`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x2` and is now `0x6`. `rip` was `0x7ff6bf3414d8` and is now `0x7ff6bf3414dd`. The instruction is 5 bytes long (`ba 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 90 of the 405 steps of `insertion`.** You find all of them in the extra book [42-sorting.pdf](../textbook/steps/42-sorting.pdf).

The other steps follow in [Week 58a](../WEEK058/WEEK058a.md).

---

## More Programs

The extra book [42-sorting.pdf](../textbook/steps/42-sorting.pdf) shows the steps of the other programs of this chapter, too: `broken` (125), `counting` (142), `far` (139), `fixed` (129), `merge` (126), `order` (17).

[Back to Week 57](WEEK057.md)
