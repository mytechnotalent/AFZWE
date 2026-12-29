# Week 47a: Every Line and Every Step in GDB

This is the second notebook of [Week 47](WEEK047.md), *Arrays: One Name for a Thousand Numbers*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `list.asm`: the source code

```nasm
;
; FILE: list.asm
;
; DESCRIPTION:
; Shows every number of a list, and its address.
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
Scores:
  dd        70, 20, 90, 40, 60                                  ; five scores
Scores_End:
Text:
  db        "number %d  distance %2d  score %d", 10, 0          ; line for one score

COUNT                         equ (Scores_End-Scores)/4         ; how many scores there are

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the list with a number that counts.
;
; @details ebx is the number of the score, r12 is the address of the list.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [Scores]                                       ; load address of the list
  mov       ebx, 0                                              ; begin with number 0
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  lea       r8d, [rbx*4]                                        ; load the distance in bytes
  mov       r9d, [r12+rbx*4]                                    ; load the score
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, COUNT                                          ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                      | **What it does**                                             |
| -------- | --------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                 | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                               | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                 | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                               | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Scores:`                                     | A name for the memory that follows. In the code, `Scores` is the address of its first byte, and `[Scores]` is what lies there. |
| 24       | `dd 70, 20, 90, 40, 60`                       | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 25       | `Scores_End:`                                 | A name for the memory that follows. In the code, `Scores_End` is the address of its first byte, and `[Scores_End]` is what lies there. |
| 26       | `Text:`                                       | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 27       | `db "number %d distance %2d score %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `COUNT equ (Scores_End-Scores)/4`             | It gives a number a name: `COUNT` means `(Scores_End-Scores)/4` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 35       | `section .text`                               | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 45       | `main:`                                       | The function `main` begins here. What it does: Walks through the list with a number that counts. |
| 46       | `.main_Push_Registers:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 47       | `push rbx`                                    | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `push r12`                                    | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 49       | `sub rsp, 40`                                 | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 50       | `lea r12, [Scores]`                           | It works out the address of `Scores` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 51       | `mov ebx, 0`                                  | It puts the number 0 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 52       | `.main_Next:`                                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 53       | `lea rcx, [Text]`                             | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `mov edx, ebx`                                | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 55       | `lea r8d, [rbx*4]`                            | It works out the address in `rbx` times 4 and puts this address into `r8d`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `mov r9d, [r12+rbx*4]`                        | It goes to the memory at the address in `r12` plus `rbx` times 4, reads 4 bytes and copies them into `r9d`. The memory keeps its number. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 57       | `call printf`                                 | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 58       | `inc ebx`                                     | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 59       | `cmp ebx, COUNT`                              | It compares the number in `ebx` (4 bytes) with the number `COUNT` (that is (Scores\_End-Scores)/4). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 60       | `jl .main_Next`                               | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 61       | `.main_Pop_Registers:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 62       | `xor eax, eax`                                | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 63       | `add rsp, 40`                                 | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 64       | `pop r12`                                     | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 65       | `pop rbx`                                     | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 66       | `ret`                                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `list` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK047
PS> nasm -f win64 list.asm
PS> gcc list.obj -o list.exe
PS> gdb -q .\list.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7c6f21450 in main ()
(gdb) x/i $rip
=> 0x7ff7c6f21450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 47 list
```

#### Step 1 of 50, line 47: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c6f27170     140702171427184        r8  0x6a7190           6975888              * rip    0x7ff7c6f21451     <main+1>
  rbx 0x7ff7c6f27040     140702171426880        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3802722f2cc4     61583156784324         cs     0x33               51
  rdx 0x69af90           6926224                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7c6f21490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7c6f27040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7c6f21450` and is now `0x7ff7c6f21451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 f2 c6 f7 7f 00 00`. As a number that is `0x7ff7c6f27040`.

#### Step 2 of 50, line 48: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c6f27170     140702171427184        r8  0x6a7190           6975888              * rip    0x7ff7c6f21453     <main+3>
  rbx 0x7ff7c6f27040     140702171426880        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3802722f2cc4     61583156784324         cs     0x33               51
  rdx 0x69af90           6926224                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7c6f27040
0x5ffe88:    0x00007ff7c6f210c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7c6f21490    0x00000000005ffedc
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7c6f21451` and is now `0x7ff7c6f21453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 50, line 49: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c6f27170     140702171427184        r8  0x6a7190           6975888              * rip    0x7ff7c6f21457     <main+7>
  rbx 0x7ff7c6f27040     140702171426880        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3802722f2cc4     61583156784324         cs     0x33               51
  rdx 0x69af90           6926224                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff7c6f21453` and is now `0x7ff7c6f21457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 50, line 50: `lea r12, [Scores]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21457 <main+7>:    lea    r12,[rip+0x1ba2]        # 0x7ff7c6f23000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c6f27170     140702171427184        r8  0x6a7190           6975888              * rip    0x7ff7c6f2145e     <main+14>
  rbx 0x7ff7c6f27040     140702171426880        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3802722f2cc4     61583156784324         cs     0x33               51
  rdx 0x69af90           6926224                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c6f23000` goes into `r12`. This is the address of `Scores`.
- **Registers:**  `r12` was `0x1` and is now `0x7ff7c6f23000`. `rip` was `0x7ff7c6f21457` and is now `0x7ff7c6f2145e`. The instruction is 7 bytes long (`4c 8d 25 a2 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 50, line 51: `mov ebx, 0`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2145e <main+14>:    mov    ebx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c6f27170     140702171427184        r8  0x6a7190           6975888              * rip    0x7ff7c6f21463     <main.main_Next>
* rbx 0x0                0                      r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3802722f2cc4     61583156784324         cs     0x33               51
  rdx 0x69af90           6926224                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `ebx`. That fills 4 bytes. Before, `ebx` held `0xc6f27040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff7c6f27040` and is now `0x0`. `rip` was `0x7ff7c6f2145e` and is now `0x7ff7c6f21463`. The instruction is 5 bytes long (`bb 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 50, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21463 <main.main_Next>:    lea    rcx,[rip+0x1baa]        # 0x7ff7c6f23014 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c6f27170     140702171427184        r8  0x6a7190           6975888              * rip    0x7ff7c6f2146a     <main.main_Next+7>
  rbx 0x0                0                      r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
* rcx 0x7ff7c6f23014     140702171410452        r10 0x3802722f2cc4     61583156784324         cs     0x33               51
  rdx 0x69af90           6926224                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c6f23014` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7c6f23014`. `rip` was `0x7ff7c6f21463` and is now `0x7ff7c6f2146a`. The instruction is 7 bytes long (`48 8d 0d aa 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 50, line 54: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2146a <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c6f27170     140702171427184        r8  0x6a7190           6975888              * rip    0x7ff7c6f2146c     <main.main_Next+9>
  rbx 0x0                0                      r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x3802722f2cc4     61583156784324         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0`. Before, `edx` held `0x69af90`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x69af90` and is now `0x0`. `rip` was `0x7ff7c6f2146a` and is now `0x7ff7c6f2146c`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 50, line 55: `lea r8d, [rbx*4]`

*load the distance in bytes*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2146c <main.main_Next+9>:    lea    r8d,[rbx*4+0x0]
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c6f27170     140702171427184      * r8  0x0                0                    * rip    0x7ff7c6f21474     <main.main_Next+17>
  rbx 0x0                0                      r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x3802722f2cc4     61583156784324         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0`. The result `0` goes into `r8d`.
- **Registers:**  `r8` was `0x6a7190` and is now `0x0`. `rip` was `0x7ff7c6f2146c` and is now `0x7ff7c6f21474`. The instruction is 8 bytes long (`44 8d 04 9d 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 50, line 56: `mov r9d, [r12+rbx*4]`

*load the score*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21474 <main.main_Next+17>:    mov    r9d,DWORD PTR [r12+rbx*4]
(gdb) x/4xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c6f27170     140702171427184        r8  0x0                0                    * rip    0x7ff7c6f21478     <main.main_Next+21>
  rbx 0x0                0                    * r9  0x46               70                     eflags 0x206              [ PF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x3802722f2cc4     61583156784324         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/4xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff7c6f23000` and `rbx` holds `0`. It calculates `r12+rbx*4` and gets `0x7ff7c6f23000`. That is the place that we call `Scores`. It copies 4 bytes from the memory at `[r12+rbx*4]` into `r9d`. The number is 70 (in hex `0x46`). Before, `r9d` held `0x6a3618`. That old number is gone now. The memory at `[r12+rbx*4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x6a3618` and is now `0x46`. `rip` was `0x7ff7c6f21474` and is now `0x7ff7c6f21478`. The instruction is 4 bytes long (`45 8b 0c 9c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c6f23000` (`Scores`): `46 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 70 (in hex `0x46`).

#### Step 10 of 50, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21478 <main.main_Next+21>:    call   0x7ff7c6f225e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2147d     <main.main_Next+26>
  rbx 0x0                0                    * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000000046
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7c6f27170` and is now `0x20`. `rcx` was `0x7ff7c6f23014` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x46` and is now `0x2042`. `r10` was `0x3802722f2cc4` and is now `0x5ffa6e`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff7c6f21478` and is now `0x7ff7c6f2147d`. The instruction is 5 bytes long (`e8 63 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 50, line 58: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2147d <main.main_Next+26>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2147f     <main.main_Next+28>
* rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000000046
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff7c6f2147d` and is now `0x7ff7c6f2147f`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 50, line 59: `cmp ebx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2147f <main.main_Next+28>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f21482     <main.main_Next+31>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000000046
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `5`. Secretly it subtracts: 1 − 5 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c6f2147f` and is now `0x7ff7c6f21482`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 50, line 60: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21482 <main.main_Next+31>:    jl     0x7ff7c6f21463 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f21463     <main.main_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000000046
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7c6f21482` and is now `0x7ff7c6f21463`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 50, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21463 <main.main_Next>:    lea    rcx,[rip+0x1baa]        # 0x7ff7c6f23014 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2146a     <main.main_Next+7>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000000046
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c6f23014` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7c6f23014`. `rip` was `0x7ff7c6f21463` and is now `0x7ff7c6f2146a`. The instruction is 7 bytes long (`48 8d 0d aa 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 50, line 54: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2146a <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2146c     <main.main_Next+9>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000000046
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7c6f2146a` and is now `0x7ff7c6f2146c`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 50, line 55: `lea r8d, [rbx*4]`

*load the distance in bytes*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2146c <main.main_Next+9>:    lea    r8d,[rbx*4+0x0]
(gdb) stepi
(gdb) info registers
  rax 0x20               32                   * r8  0x4                4                    * rip    0x7ff7c6f21474     <main.main_Next+17>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000000046
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `1`. The result `4` goes into `r8d`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4`. `rip` was `0x7ff7c6f2146c` and is now `0x7ff7c6f21474`. The instruction is 8 bytes long (`44 8d 04 9d 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 50, line 56: `mov r9d, [r12+rbx*4]`

*load the score*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21474 <main.main_Next+17>:    mov    r9d,DWORD PTR [r12+rbx*4]
(gdb) x/4xb 0x7ff7c6f23004
0x7ff7c6f23004 <__data_start__+4>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x4                4                    * rip    0x7ff7c6f21478     <main.main_Next+21>
  rbx 0x1                1                    * r9  0x14               20                     eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000000046
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/4xb 0x7ff7c6f23004
0x7ff7c6f23004 <__data_start__+4>:    0x14    0x00    0x00    0x00
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff7c6f23000` and `rbx` holds `1`. It calculates `r12+rbx*4` and gets `0x7ff7c6f23004`. That is the place that we call `Scores+4`. It copies 4 bytes from the memory at `[r12+rbx*4]` into `r9d`. The number is 20 (in hex `0x14`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r12+rbx*4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x14`. `rip` was `0x7ff7c6f21474` and is now `0x7ff7c6f21478`. The instruction is 4 bytes long (`45 8b 0c 9c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c6f23004` (`Scores+4`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 18 of 50, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21478 <main.main_Next+21>:    call   0x7ff7c6f225e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2147d     <main.main_Next+26>
  rbx 0x1                1                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x0000000000000004    0x0000000000000014
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7c6f23014` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x4` and is now `0x7ffffffffffffffc`. `r9` was `0x14` and is now `0x2042`. `rip` was `0x7ff7c6f21478` and is now `0x7ff7c6f2147d`. The instruction is 5 bytes long (`e8 63 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 50, line 58: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2147d <main.main_Next+26>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2147f     <main.main_Next+28>
* rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x0000000000000004    0x0000000000000014
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff7c6f2147d` and is now `0x7ff7c6f2147f`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 50, line 59: `cmp ebx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2147f <main.main_Next+28>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f21482     <main.main_Next+31>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x0000000000000004    0x0000000000000014
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `5`. Secretly it subtracts: 2 − 5 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c6f2147f` and is now `0x7ff7c6f21482`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 50, line 60: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21482 <main.main_Next+31>:    jl     0x7ff7c6f21463 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f21463     <main.main_Next>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x0000000000000004    0x0000000000000014
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7c6f21482` and is now `0x7ff7c6f21463`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 50, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21463 <main.main_Next>:    lea    rcx,[rip+0x1baa]        # 0x7ff7c6f23014 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2146a     <main.main_Next+7>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x0000000000000004    0x0000000000000014
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c6f23014` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7c6f23014`. `rip` was `0x7ff7c6f21463` and is now `0x7ff7c6f2146a`. The instruction is 7 bytes long (`48 8d 0d aa 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 50, line 54: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2146a <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2146c     <main.main_Next+9>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x0000000000000004    0x0000000000000014
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `2`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff7c6f2146a` and is now `0x7ff7c6f2146c`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 50, line 55: `lea r8d, [rbx*4]`

*load the distance in bytes*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2146c <main.main_Next+9>:    lea    r8d,[rbx*4+0x0]
(gdb) stepi
(gdb) info registers
  rax 0x20               32                   * r8  0x8                8                    * rip    0x7ff7c6f21474     <main.main_Next+17>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x0000000000000004    0x0000000000000014
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `2`. The result `8` goes into `r8d`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x8`. `rip` was `0x7ff7c6f2146c` and is now `0x7ff7c6f21474`. The instruction is 8 bytes long (`44 8d 04 9d 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 50, line 56: `mov r9d, [r12+rbx*4]`

*load the score*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21474 <main.main_Next+17>:    mov    r9d,DWORD PTR [r12+rbx*4]
(gdb) x/4xb 0x7ff7c6f23008
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x8                8                    * rip    0x7ff7c6f21478     <main.main_Next+21>
  rbx 0x2                2                    * r9  0x5a               90                     eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000001
0x5ffe60:    0x0000000000000004    0x0000000000000014
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/4xb 0x7ff7c6f23008
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff7c6f23000` and `rbx` holds `2`. It calculates `r12+rbx*4` and gets `0x7ff7c6f23008`. That is the place that we call `Scores+8`. It copies 4 bytes from the memory at `[r12+rbx*4]` into `r9d`. The number is 90 (in hex `0x5a`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r12+rbx*4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x5a`. `rip` was `0x7ff7c6f21474` and is now `0x7ff7c6f21478`. The instruction is 4 bytes long (`45 8b 0c 9c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c6f23008` (`Scores+8`): `5a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 90 (in hex `0x5a`).

#### Step 26 of 50, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21478 <main.main_Next+21>:    call   0x7ff7c6f225e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2147d     <main.main_Next+26>
  rbx 0x2                2                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000002
0x5ffe60:    0x0000000000000008    0x000000000000005a
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7c6f23014` and is now `0x5ffda0`. `rdx` was `0x2` and is now `0x10000`. `r8` was `0x8` and is now `0x7ffffffffffffffc`. `r9` was `0x5a` and is now `0x2042`. `rip` was `0x7ff7c6f21478` and is now `0x7ff7c6f2147d`. The instruction is 5 bytes long (`e8 63 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 50, line 58: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2147d <main.main_Next+26>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2147f     <main.main_Next+28>
* rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000002
0x5ffe60:    0x0000000000000008    0x000000000000005a
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x7ff7c6f2147d` and is now `0x7ff7c6f2147f`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 50, line 59: `cmp ebx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2147f <main.main_Next+28>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f21482     <main.main_Next+31>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000002
0x5ffe60:    0x0000000000000008    0x000000000000005a
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c6f2147f` and is now `0x7ff7c6f21482`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 50, line 60: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21482 <main.main_Next+31>:    jl     0x7ff7c6f21463 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f21463     <main.main_Next>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000002
0x5ffe60:    0x0000000000000008    0x000000000000005a
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7c6f21482` and is now `0x7ff7c6f21463`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 50, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21463 <main.main_Next>:    lea    rcx,[rip+0x1baa]        # 0x7ff7c6f23014 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2146a     <main.main_Next+7>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000002
0x5ffe60:    0x0000000000000008    0x000000000000005a
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c6f23014` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7c6f23014`. `rip` was `0x7ff7c6f21463` and is now `0x7ff7c6f2146a`. The instruction is 7 bytes long (`48 8d 0d aa 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 50, line 54: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2146a <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2146c     <main.main_Next+9>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x3                3                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000002
0x5ffe60:    0x0000000000000008    0x000000000000005a
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `3`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3`. `rip` was `0x7ff7c6f2146a` and is now `0x7ff7c6f2146c`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 50, line 55: `lea r8d, [rbx*4]`

*load the distance in bytes*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2146c <main.main_Next+9>:    lea    r8d,[rbx*4+0x0]
(gdb) stepi
(gdb) info registers
  rax 0x20               32                   * r8  0xc                12                   * rip    0x7ff7c6f21474     <main.main_Next+17>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000002
0x5ffe60:    0x0000000000000008    0x000000000000005a
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `3`. The result 12 (in hex `0xc`) goes into `r8d`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xc`. `rip` was `0x7ff7c6f2146c` and is now `0x7ff7c6f21474`. The instruction is 8 bytes long (`44 8d 04 9d 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 50, line 56: `mov r9d, [r12+rbx*4]`

*load the score*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21474 <main.main_Next+17>:    mov    r9d,DWORD PTR [r12+rbx*4]
(gdb) x/4xb 0x7ff7c6f2300c
0x7ff7c6f2300c <__data_start__+12>:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0xc                12                   * rip    0x7ff7c6f21478     <main.main_Next+21>
  rbx 0x3                3                    * r9  0x28               40                     eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000002
0x5ffe60:    0x0000000000000008    0x000000000000005a
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/4xb 0x7ff7c6f2300c
0x7ff7c6f2300c <__data_start__+12>:    0x28    0x00    0x00    0x00
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff7c6f23000` and `rbx` holds `3`. It calculates `r12+rbx*4` and gets `0x7ff7c6f2300c`. That is the place that we call `Scores+12`. It copies 4 bytes from the memory at `[r12+rbx*4]` into `r9d`. The number is 40 (in hex `0x28`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r12+rbx*4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x28`. `rip` was `0x7ff7c6f21474` and is now `0x7ff7c6f21478`. The instruction is 4 bytes long (`45 8b 0c 9c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c6f2300c` (`Scores+12`): `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 34 of 50, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21478 <main.main_Next+21>:    call   0x7ff7c6f225e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2147d     <main.main_Next+26>
  rbx 0x3                3                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000003
0x5ffe60:    0x000000000000000c    0x0000000000000028
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7c6f23014` and is now `0x5ffda0`. `rdx` was `0x3` and is now `0x10000`. `r8` was `0xc` and is now `0x7ffffffffffffffc`. `r9` was `0x28` and is now `0x2042`. `rip` was `0x7ff7c6f21478` and is now `0x7ff7c6f2147d`. The instruction is 5 bytes long (`e8 63 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 50, line 58: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2147d <main.main_Next+26>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2147f     <main.main_Next+28>
* rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000003
0x5ffe60:    0x000000000000000c    0x0000000000000028
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x7ff7c6f2147d` and is now `0x7ff7c6f2147f`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 50, line 59: `cmp ebx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2147f <main.main_Next+28>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f21482     <main.main_Next+31>
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000003
0x5ffe60:    0x000000000000000c    0x0000000000000028
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `5`. Secretly it subtracts: 4 − 5 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c6f2147f` and is now `0x7ff7c6f21482`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 50, line 60: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21482 <main.main_Next+31>:    jl     0x7ff7c6f21463 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f21463     <main.main_Next>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000003
0x5ffe60:    0x000000000000000c    0x0000000000000028
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7c6f21482` and is now `0x7ff7c6f21463`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 50, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21463 <main.main_Next>:    lea    rcx,[rip+0x1baa]        # 0x7ff7c6f23014 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2146a     <main.main_Next+7>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000003
0x5ffe60:    0x000000000000000c    0x0000000000000028
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c6f23014` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7c6f23014`. `rip` was `0x7ff7c6f21463` and is now `0x7ff7c6f2146a`. The instruction is 7 bytes long (`48 8d 0d aa 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 50, line 54: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2146a <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2146c     <main.main_Next+9>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x4                4                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000003
0x5ffe60:    0x000000000000000c    0x0000000000000028
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `4`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x4`. `rip` was `0x7ff7c6f2146a` and is now `0x7ff7c6f2146c`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 50, line 55: `lea r8d, [rbx*4]`

*load the distance in bytes*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2146c <main.main_Next+9>:    lea    r8d,[rbx*4+0x0]
(gdb) stepi
(gdb) info registers
  rax 0x20               32                   * r8  0x10               16                   * rip    0x7ff7c6f21474     <main.main_Next+17>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000003
0x5ffe60:    0x000000000000000c    0x0000000000000028
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `4`. The result 16 (in hex `0x10`) goes into `r8d`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x10`. `rip` was `0x7ff7c6f2146c` and is now `0x7ff7c6f21474`. The instruction is 8 bytes long (`44 8d 04 9d 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 50, line 56: `mov r9d, [r12+rbx*4]`

*load the score*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21474 <main.main_Next+17>:    mov    r9d,DWORD PTR [r12+rbx*4]
(gdb) x/4xb 0x7ff7c6f23010
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x10               16                   * rip    0x7ff7c6f21478     <main.main_Next+21>
  rbx 0x4                4                    * r9  0x3c               60                     eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7c6f23014     140702171410452        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000003
0x5ffe60:    0x000000000000000c    0x0000000000000028
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/4xb 0x7ff7c6f23010
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff7c6f23000` and `rbx` holds `4`. It calculates `r12+rbx*4` and gets `0x7ff7c6f23010`. That is the place that we call `Scores+16`. It copies 4 bytes from the memory at `[r12+rbx*4]` into `r9d`. The number is 60 (in hex `0x3c`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r12+rbx*4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x3c`. `rip` was `0x7ff7c6f21474` and is now `0x7ff7c6f21478`. The instruction is 4 bytes long (`45 8b 0c 9c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c6f23010` (`Scores+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 42 of 50, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21478 <main.main_Next+21>:    call   0x7ff7c6f225e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2147d     <main.main_Next+26>
  rbx 0x4                4                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000004
0x5ffe60:    0x0000000000000010    0x000000000000003c
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7c6f23014` and is now `0x5ffda0`. `rdx` was `0x4` and is now `0x10000`. `r8` was `0x10` and is now `0x7ffffffffffffffc`. `r9` was `0x3c` and is now `0x2042`. `rip` was `0x7ff7c6f21478` and is now `0x7ff7c6f2147d`. The instruction is 5 bytes long (`e8 63 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 50, line 58: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2147d <main.main_Next+26>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2147f     <main.main_Next+28>
* rbx 0x5                5                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000004
0x5ffe60:    0x0000000000000010    0x000000000000003c
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ebx` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `rbx` was `0x4` and is now `0x5`. `rip` was `0x7ff7c6f2147d` and is now `0x7ff7c6f2147f`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 50, line 59: `cmp ebx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2147f <main.main_Next+28>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f21482     <main.main_Next+31>
  rbx 0x5                5                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000004
0x5ffe60:    0x0000000000000010    0x000000000000003c
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `5`, with the number `5`. Secretly it subtracts: 5 − 5 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c6f2147f` and is now `0x7ff7c6f21482`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 50, line 60: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21482 <main.main_Next+31>:    jl     0x7ff7c6f21463 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f21484     <main.main_Pop_Regi…
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000004
0x5ffe60:    0x0000000000000010    0x000000000000003c
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7c6f21482` and is now `0x7ff7c6f21484`. The instruction is 2 bytes long (`7c df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 50, line 62: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21484 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f21486     <main.main_Pop_Regi…
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c6f27040    0x0000000000000004
0x5ffe60:    0x0000000000000010    0x000000000000003c
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 32 (in hex `0x20`).
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rip` was `0x7ff7c6f21484` and is now `0x7ff7c6f21486`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 50, line 63: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c6f21486 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2148a     <main.main_Pop_Regi…
  rbx 0x5                5                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7c6f23000     140702171410432        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7c6f27040
0x5ffe88:    0x00007ff7c6f210c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7c6f21490    0x00000000005ffedc
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff7c6f21486` and is now `0x7ff7c6f2148a`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 48 of 50, line 64: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2148a <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2148c     <main.main_Pop_Regi…
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7c6f27040    0x00007ff7c6f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7c6f21490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x7ff7c6f23000` and is now `0x1`. `rip` was `0x7ff7c6f2148a` and is now `0x7ff7c6f2148c`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 49 of 50, line 65: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2148c <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f2148d     <main.main_Pop_Regi…
* rbx 0x7ff7c6f27040     140702171426880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7c6f210c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7c6f21490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7c6f27040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x5` and is now `0x7ff7c6f27040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7c6f2148c` and is now `0x7ff7c6f2148d`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 f2 c6 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 50 of 50, line 66: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7c6f2148d <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c6f210c9     <__tmainCRTStartup+…
  rbx 0x7ff7c6f27040     140702171426880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff7c6f27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7c6f21490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/55xb 0x7ff7c6f23000
0x7ff7c6f23000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff7c6f23008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff7c6f23010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x7ff7c6f23018 <Text+4>:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x7ff7c6f23020 <Text+12>:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x7ff7c6f23028 <Text+20>:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x7ff7c6f23030 <Text+28>:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7c6f210c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7c6f2148d` and is now `0x7ff7c6f210c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 f2 c6 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `sizes.asm`: the source code

```nasm
;
; FILE: sizes.asm
;
; DESCRIPTION:
; Loads number 3 of four lists with four sizes.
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
Bytes:
  db        10, 11, 12, 13                                      ; 1 byte for each number
Words:
  dw        20, 21, 22, 23                                      ; 2 bytes for each number
Dwords:
  dd        30, 31, 32, 33                                      ; 4 bytes for each number
Qwords:
  dq        40, 41, 42, 43                                      ; 8 bytes for each number
Text:
  db        "%d %d", 10, 0                                      ; line for two numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the last number of each list.
;
; @details The factor behind the star is the size of one number.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, 3                                              ; always number 3
.main_Small:
  lea       r12, [Bytes]                                        ; load address of the bytes
  movzx     edx, byte [r12+rbx]                                 ; 3 times 1 byte further
  lea       r12, [Words]                                        ; load address of the words
  movzx     r8d, word [r12+rbx*2]                               ; 3 times 2 bytes further
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Large:
  lea       r12, [Dwords]                                       ; load address of the dwords
  mov       edx, [r12+rbx*4]                                    ; 3 times 4 bytes further
  lea       r12, [Qwords]                                       ; load address of the qwords
  mov       r8, [r12+rbx*8]                                     ; 3 times 8 bytes further
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                      | **What it does**                                             |
| -------- | ----------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                 | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`               | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                 | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`               | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Bytes:`                      | A name for the memory that follows. In the code, `Bytes` is the address of its first byte, and `[Bytes]` is what lies there. |
| 24       | `db 10, 11, 12, 13`           | It writes 4 numbers into memory. `db` means 1 byte for each number. |
| 25       | `Words:`                      | A name for the memory that follows. In the code, `Words` is the address of its first byte, and `[Words]` is what lies there. |
| 26       | `dw 20, 21, 22, 23`           | It writes 4 numbers into memory. `dw` means 2 bytes for each number. |
| 27       | `Dwords:`                     | A name for the memory that follows. In the code, `Dwords` is the address of its first byte, and `[Dwords]` is what lies there. |
| 28       | `dd 30, 31, 32, 33`           | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 29       | `Qwords:`                     | A name for the memory that follows. In the code, `Qwords` is the address of its first byte, and `[Qwords]` is what lies there. |
| 30       | `dq 40, 41, 42, 43`           | It writes 4 numbers into memory. `dq` means 8 bytes for each number. |
| 31       | `Text:`                       | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 32       | `db "%d %d", 10, 0`           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `section .text`               | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `main:`                       | The function `main` begins here. What it does: Shows the last number of each list. |
| 49       | `.main_Push_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 50       | `push rbx`                    | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `push r12`                    | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 52       | `sub rsp, 40`                 | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 53       | `mov ebx, 3`                  | It puts the number 3 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 54       | `.main_Small:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Small`. |
| 55       | `lea r12, [Bytes]`            | It works out the address of `Bytes` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `movzx edx, byte [r12+rbx]`   | It copies the number in memory at the address in `r12` plus `rbx` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 57       | `lea r12, [Words]`            | It works out the address of `Words` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `movzx r8d, word [r12+rbx*2]` | It copies the number in memory at the address in `r12` plus `rbx` times 2 (2 bytes) into the larger register `r8d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 59       | `lea rcx, [Text]`             | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `call printf`                 | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 61       | `.main_Large:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Large`. |
| 62       | `lea r12, [Dwords]`           | It works out the address of `Dwords` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `mov edx, [r12+rbx*4]`        | It goes to the memory at the address in `r12` plus `rbx` times 4, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 64       | `lea r12, [Qwords]`           | It works out the address of `Qwords` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `mov r8, [r12+rbx*8]`         | It goes to the memory at the address in `r12` plus `rbx` times 8, reads 8 bytes and copies them into `r8`. The memory keeps its number. The old number in `r8` is gone. No flag changes. |
| 66       | `lea rcx, [Text]`             | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `call printf`                 | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 68       | `.main_Pop_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 69       | `xor eax, eax`                | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `add rsp, 40`                 | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 71       | `pop r12`                     | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 72       | `pop rbx`                     | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 73       | `ret`                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `sizes` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK047
PS> nasm -f win64 sizes.asm
PS> gcc sizes.obj -o sizes.exe
PS> gdb -q .\sizes.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff606d51450 in main ()
(gdb) x/i $rip
=> 0x7ff606d51450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 47 sizes
```

#### Step 1 of 21, line 50: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff606d51450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff606d57170     140694653333872        r8  0x6671a0           6713760              * rip    0x7ff606d51451     <main+1>
  rbx 0x7ff606d57040     140694653333568        r9  0x663698           6698648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfd73d1cbddb7     278673882865079        cs     0x33               51
  rdx 0x65ded0           6676176                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff606d514b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff606d57040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff606d51450` and is now `0x7ff606d51451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 d5 06 f6 7f 00 00`. As a number that is `0x7ff606d57040`.

#### Step 2 of 21, line 51: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff606d51451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff606d57170     140694653333872        r8  0x6671a0           6713760              * rip    0x7ff606d51453     <main+3>
  rbx 0x7ff606d57040     140694653333568        r9  0x663698           6698648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfd73d1cbddb7     278673882865079        cs     0x33               51
  rdx 0x65ded0           6676176                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff606d57040
0x5ffe88:    0x00007ff606d510c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff606d514b0    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff606d51451` and is now `0x7ff606d51453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 21, line 52: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff606d51453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff606d57170     140694653333872        r8  0x6671a0           6713760              * rip    0x7ff606d51457     <main+7>
  rbx 0x7ff606d57040     140694653333568        r9  0x663698           6698648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfd73d1cbddb7     278673882865079        cs     0x33               51
  rdx 0x65ded0           6676176                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff606d51453` and is now `0x7ff606d51457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 21, line 53: `mov ebx, 3`

*always number 3*

```text
(gdb) x/i $rip
=> 0x7ff606d51457 <main+7>:    mov    ebx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ff606d57170     140694653333872        r8  0x6671a0           6713760              * rip    0x7ff606d5145c     <main.main_Small>
* rbx 0x3                3                      r9  0x663698           6698648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfd73d1cbddb7     278673882865079        cs     0x33               51
  rdx 0x65ded0           6676176                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
```

- **What:** It puts the number `3` into `ebx`. That fills 4 bytes. Before, `ebx` held `0x6d57040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff606d57040` and is now `0x3`. `rip` was `0x7ff606d51457` and is now `0x7ff606d5145c`. The instruction is 5 bytes long (`bb 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 21, line 55: `lea r12, [Bytes]`

*load address of the bytes*

```text
(gdb) x/i $rip
=> 0x7ff606d5145c <main.main_Small>:    lea    r12,[rip+0x1b9d]        # 0x7ff606d53000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff606d57170     140694653333872        r8  0x6671a0           6713760              * rip    0x7ff606d51463     <main.main_Small+7>
  rbx 0x3                3                      r9  0x663698           6698648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfd73d1cbddb7     278673882865079        cs     0x33               51
  rdx 0x65ded0           6676176                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff606d53000     140694653317120        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff606d53000` goes into `r12`. This is the address of `Bytes`.
- **Registers:**  `r12` was `0x1` and is now `0x7ff606d53000`. `rip` was `0x7ff606d5145c` and is now `0x7ff606d51463`. The instruction is 7 bytes long (`4c 8d 25 9d 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 21, line 56: `movzx edx, byte [r12+rbx]`

*3 times 1 byte further*

```text
(gdb) x/i $rip
=> 0x7ff606d51463 <main.main_Small+7>:    movzx  edx,BYTE PTR [r12+rbx*1]
(gdb) x/1xb 0x7ff606d53003
0x7ff606d53003 <__data_start__+3>:    0x0d
(gdb) stepi
(gdb) info registers
  rax 0x7ff606d57170     140694653333872        r8  0x6671a0           6713760              * rip    0x7ff606d51468     <main.main_Small+12>
  rbx 0x3                3                      r9  0x663698           6698648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfd73d1cbddb7     278673882865079        cs     0x33               51
* rdx 0xd                13                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff606d53000     140694653317120        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
(gdb) x/1xb 0x7ff606d53003
0x7ff606d53003 <__data_start__+3>:    0x0d
```

- **What:** First the processor works out the address. `r12` holds `0x7ff606d53000` and `rbx` holds `3`. It calculates `r12+rbx` and gets `0x7ff606d53003`. That is the place that we call `Bytes+3`. It takes the small number 13 (in hex `0xd`) from the memory at `[r12+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 13 (in hex `0xd`).
- **Registers:**  `rdx` was `0x65ded0` and is now `0xd`. `rip` was `0x7ff606d51463` and is now `0x7ff606d51468`. The instruction is 5 bytes long (`41 0f b6 14 1c`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff606d53003` (`Bytes+3`): `0d`. The lowest byte stands first. Reading does not change them.

#### Step 7 of 21, line 57: `lea r12, [Words]`

*load address of the words*

```text
(gdb) x/i $rip
=> 0x7ff606d51468 <main.main_Small+12>:    lea    r12,[rip+0x1b95]        # 0x7ff606d53004 <Words>
(gdb) stepi
(gdb) info registers
  rax 0x7ff606d57170     140694653333872        r8  0x6671a0           6713760              * rip    0x7ff606d5146f     <main.main_Small+19>
  rbx 0x3                3                      r9  0x663698           6698648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfd73d1cbddb7     278673882865079        cs     0x33               51
  rdx 0xd                13                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff606d53004     140694653317124        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff606d53004` goes into `r12`. This is the address of `Words`.
- **Registers:**  `r12` was `0x7ff606d53000` and is now `0x7ff606d53004`. `rip` was `0x7ff606d51468` and is now `0x7ff606d5146f`. The instruction is 7 bytes long (`4c 8d 25 95 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 21, line 58: `movzx r8d, word [r12+rbx*2]`

*3 times 2 bytes further*

```text
(gdb) x/i $rip
=> 0x7ff606d5146f <main.main_Small+19>:    movzx  r8d,WORD PTR [r12+rbx*2]
(gdb) x/2xb 0x7ff606d5300a
0x7ff606d5300a <Words+6>:    0x17    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff606d57170     140694653333872      * r8  0x17               23                   * rip    0x7ff606d51474     <main.main_Small+24>
  rbx 0x3                3                      r9  0x663698           6698648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfd73d1cbddb7     278673882865079        cs     0x33               51
  rdx 0xd                13                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff606d53004     140694653317124        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
(gdb) x/2xb 0x7ff606d5300a
0x7ff606d5300a <Words+6>:    0x17    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff606d53004` and `rbx` holds `3`. It calculates `r12+rbx*2` and gets `0x7ff606d5300a`. That is the place that we call `Words+6`. It takes the small number 23 (in hex `0x17`) from the memory at `[r12+rbx*2]` (2 bytes) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is 23 (in hex `0x17`).
- **Registers:**  `r8` was `0x6671a0` and is now `0x17`. `rip` was `0x7ff606d5146f` and is now `0x7ff606d51474`. The instruction is 5 bytes long (`45 0f b7 04 5c`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff606d5300a` (`Words+6`): `17 00`. The lowest byte stands first. Reading does not change them. As a number that is 23 (in hex `0x17`).

#### Step 9 of 21, line 59: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff606d51474 <main.main_Small+24>:    lea    rcx,[rip+0x1bc1]        # 0x7ff606d5303c <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff606d57170     140694653333872        r8  0x17               23                   * rip    0x7ff606d5147b     <main.main_Small+31>
  rbx 0x3                3                      r9  0x663698           6698648                eflags 0x206              [ PF IF ]
* rcx 0x7ff606d5303c     140694653317180        r10 0xfd73d1cbddb7     278673882865079        cs     0x33               51
  rdx 0xd                13                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff606d53004     140694653317124        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff606d5303c` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff606d5303c`. `rip` was `0x7ff606d51474` and is now `0x7ff606d5147b`. The instruction is 7 bytes long (`48 8d 0d c1 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 21, line 60: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff606d5147b <main.main_Small+31>:    call   0x7ff606d52600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff606d51480     <main.main_Large>
  rbx 0x3                3                    * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff606d53004     140694653317124        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x000000000000000d
0x5ffe60:    0x0000000000000017    0x0000000000663698
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff606d57170` and is now `0x6`. `rcx` was `0x7ff606d5303c` and is now `0x5ffda0`. `rdx` was `0xd` and is now `0x10000`. `r8` was `0x17` and is now `0x7ffffffffffffffc`. `r9` was `0x663698` and is now `0x2042`. `r10` was `0xfd73d1cbddb7` and is now `0x5ffa6e`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff606d5147b` and is now `0x7ff606d51480`. The instruction is 5 bytes long (`e8 80 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 21, line 62: `lea r12, [Dwords]`

*load address of the dwords*

```text
(gdb) x/i $rip
=> 0x7ff606d51480 <main.main_Large>:    lea    r12,[rip+0x1b85]        # 0x7ff606d5300c <Dwords>
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff606d51487     <main.main_Large+7>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff606d5300c     140694653317132        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x000000000000000d
0x5ffe60:    0x0000000000000017    0x0000000000663698
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff606d5300c` goes into `r12`. This is the address of `Dwords`.
- **Registers:**  `r12` was `0x7ff606d53004` and is now `0x7ff606d5300c`. `rip` was `0x7ff606d51480` and is now `0x7ff606d51487`. The instruction is 7 bytes long (`4c 8d 25 85 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 21, line 63: `mov edx, [r12+rbx*4]`

*3 times 4 bytes further*

```text
(gdb) x/i $rip
=> 0x7ff606d51487 <main.main_Large+7>:    mov    edx,DWORD PTR [r12+rbx*4]
(gdb) x/4xb 0x7ff606d53018
0x7ff606d53018 <Dwords+12>:    0x21    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff606d5148b     <main.main_Large+11>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x21               33                     r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff606d5300c     140694653317132        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x000000000000000d
0x5ffe60:    0x0000000000000017    0x0000000000663698
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
(gdb) x/4xb 0x7ff606d53018
0x7ff606d53018 <Dwords+12>:    0x21    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff606d5300c` and `rbx` holds `3`. It calculates `r12+rbx*4` and gets `0x7ff606d53018`. That is the place that we call `Dwords+12`. It copies 4 bytes from the memory at `[r12+rbx*4]` into `edx`. The number is 33 (in hex `0x21`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[r12+rbx*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x21`. `rip` was `0x7ff606d51487` and is now `0x7ff606d5148b`. The instruction is 4 bytes long (`41 8b 14 9c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff606d53018` (`Dwords+12`): `21 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 33 (in hex `0x21`).

#### Step 13 of 21, line 64: `lea r12, [Qwords]`

*load address of the qwords*

```text
(gdb) x/i $rip
=> 0x7ff606d5148b <main.main_Large+11>:    lea    r12,[rip+0x1b8a]        # 0x7ff606d5301c <Qwords>
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff606d51492     <main.main_Large+18>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x21               33                     r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff606d5301c     140694653317148        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x000000000000000d
0x5ffe60:    0x0000000000000017    0x0000000000663698
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff606d5301c` goes into `r12`. This is the address of `Qwords`.
- **Registers:**  `r12` was `0x7ff606d5300c` and is now `0x7ff606d5301c`. `rip` was `0x7ff606d5148b` and is now `0x7ff606d51492`. The instruction is 7 bytes long (`4c 8d 25 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 21, line 65: `mov r8, [r12+rbx*8]`

*3 times 8 bytes further*

```text
(gdb) x/i $rip
=> 0x7ff606d51492 <main.main_Large+18>:    mov    r8,QWORD PTR [r12+rbx*8]
(gdb) x/8xb 0x7ff606d53034
0x7ff606d53034 <Qwords+24>:    0x2b    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6                6                    * r8  0x2b               43                   * rip    0x7ff606d51496     <main.main_Large+22>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x21               33                     r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff606d5301c     140694653317148        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x000000000000000d
0x5ffe60:    0x0000000000000017    0x0000000000663698
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
(gdb) x/8xb 0x7ff606d53034
0x7ff606d53034 <Qwords+24>:    0x2b    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff606d5301c` and `rbx` holds `3`. It calculates `r12+rbx*8` and gets `0x7ff606d53034`. That is the place that we call `Qwords+24`. It copies 8 bytes from the memory at `[r12+rbx*8]` into `r8`. The number is 43 (in hex `0x2b`). Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. The memory at `[r12+rbx*8]` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2b`. `rip` was `0x7ff606d51492` and is now `0x7ff606d51496`. The instruction is 4 bytes long (`4d 8b 04 dc`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff606d53034` (`Qwords+24`): `2b 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 43 (in hex `0x2b`).

#### Step 15 of 21, line 66: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff606d51496 <main.main_Large+22>:    lea    rcx,[rip+0x1b9f]        # 0x7ff606d5303c <Text>
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x2b               43                   * rip    0x7ff606d5149d     <main.main_Large+29>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff606d5303c     140694653317180        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x21               33                     r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff606d5301c     140694653317148        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x000000000000000d
0x5ffe60:    0x0000000000000017    0x0000000000663698
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff606d5303c` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff606d5303c`. `rip` was `0x7ff606d51496` and is now `0x7ff606d5149d`. The instruction is 7 bytes long (`48 8d 0d 9f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 21, line 67: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff606d5149d <main.main_Large+29>:    call   0x7ff606d52600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x6                6                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff606d514a2     <main.main_Pop_Regi…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff606d5301c     140694653317148        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x0000000000000021
0x5ffe60:    0x000000000000002b    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff606d5303c` and is now `0x5ffda0`. `rdx` was `0x21` and is now `0x10000`. `r8` was `0x2b` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff606d5149d` and is now `0x7ff606d514a2`. The instruction is 5 bytes long (`e8 5e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 21, line 69: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff606d514a2 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff606d514a4     <main.main_Pop_Regi…
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff606d5301c     140694653317148        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff606d57040    0x0000000000000021
0x5ffe60:    0x000000000000002b    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `6`.
- **Registers:**  `rax` was `0x6` and is now `0x0`. `rip` was `0x7ff606d514a2` and is now `0x7ff606d514a4`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 21, line 70: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff606d514a4 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff606d514a8     <main.main_Pop_Regi…
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff606d5301c     140694653317148        ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff606d57040
0x5ffe88:    0x00007ff606d510c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff606d514b0    0x00000000005ffedc
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff606d514a4` and is now `0x7ff606d514a8`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 19 of 21, line 71: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff606d514a8 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff606d514aa     <main.main_Pop_Regi…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff606d57040    0x00007ff606d510c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff606d514b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x7ff606d5301c` and is now `0x1`. `rip` was `0x7ff606d514a8` and is now `0x7ff606d514aa`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 20 of 21, line 72: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff606d514aa <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff606d514ab     <main.main_Pop_Regi…
* rbx 0x7ff606d57040     140694653333568        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff606d510c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff606d514b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff606d57040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x3` and is now `0x7ff606d57040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff606d514aa` and is now `0x7ff606d514ab`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 d5 06 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 21 of 21, line 73: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff606d514ab <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff606d510c9     <__tmainCRTStartup+…
  rbx 0x7ff606d57040     140694653333568        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x65ded0           6676176                es     0x2b               43
  rbp 0x7ff606d57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x65de50           6676048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff606d514b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff606d510c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff606d514ab` and is now `0x7ff606d510c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 d5 06 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `highest.asm`: the source code

```nasm
;
; FILE: highest.asm
;
; DESCRIPTION:
; Finds the highest number of a list.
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
Scores:
  dd        70, 20, 90, 40, 60                                  ; five scores
Text:
  db        "highest score: %d", 10, 0                          ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds the highest number of a list.
;
; @details eax holds the highest one so far. The list must not be empty.
;
; @param   rcx  address of the list
; @param   edx  how many numbers
; @retval  eax  the highest number
;
Highest:
.Highest_Start:
  mov       eax, [rcx]                                          ; begin with the first number
  xor       r10d, r10d                                          ; begin at number 0
.Highest_Next:
  cmp       [rcx+r10*4], eax                                    ; compare with the highest so far
  jle       .Highest_Skip                                       ; branch if it is not higher
  mov       eax, [rcx+r10*4]                                    ; keep it
.Highest_Skip:
  inc       r10d                                                ; go to the next number
  cmp       r10d, edx                                           ; compare with the count
  jl        .Highest_Next                                       ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Shows the highest of five scores.
;
; @details The function gets an address and a count.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Scores]                                       ; load address of the list
  mov       edx, 5                                              ; load the count
  call      Highest                                             ; find it
  mov       edx, eax                                            ; load the result
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                 | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Scores:`                       | A name for the memory that follows. In the code, `Scores` is the address of its first byte, and `[Scores]` is what lies there. |
| 24       | `dd 70, 20, 90, 40, 60`         | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 25       | `Text:`                         | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "highest score: %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 43       | `Highest:`                      | The function `Highest` begins here. What it does: Finds the highest number of a list. |
| 44       | `.Highest_Start:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Highest_Start`. |
| 45       | `mov eax, [rcx]`                | It goes to the memory at the address in `rcx`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 46       | `xor r10d, r10d`                | It compares `r10d` with itself, bit by bit. Equal bits give 0, so `r10d` becomes 0. This is the short way to write 0 into a register. Writing to `r10d` sets the upper half of `r10` to 0. ZF becomes 1. |
| 47       | `.Highest_Next:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Highest_Next`. |
| 48       | `cmp [rcx+r10*4], eax`          | It compares the number in memory at the address in `rcx` plus `r10` times 4 (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 49       | `jle .Highest_Skip`             | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.Highest_Skip`. If no, it simply goes on with the next line. |
| 50       | `mov eax, [rcx+r10*4]`          | It goes to the memory at the address in `rcx` plus `r10` times 4, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 51       | `.Highest_Skip:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Highest_Skip`. |
| 52       | `inc r10d`                      | It adds 1 to `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 53       | `cmp r10d, edx`                 | It compares the number in `r10d` (4 bytes) with the number in `edx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 54       | `jl .Highest_Next`              | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Highest_Next`. If no, it simply goes on with the next line. |
| 55       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 65       | `main:`                         | The function `main` begins here. What it does: Shows the highest of five scores. |
| 66       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 67       | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 68       | `lea rcx, [Scores]`             | It works out the address of `Scores` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `mov edx, 5`                    | It puts the number 5 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 70       | `call Highest`                  | It calls the function `Highest`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Highest`. When `Highest` is done, its `ret` comes back to the next line. What `Highest` does: Finds the highest number of a list. |
| 71       | `mov edx, eax`                  | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 72       | `lea rcx, [Text]`               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 74       | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 75       | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 76       | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 77       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `highest` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK047
PS> nasm -f win64 highest.asm
PS> gcc highest.obj -o highest.exe
PS> gdb -q .\highest.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff716071468 in main ()
(gdb) x/i $rip
=> 0x7ff716071468 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 47 highest
```

#### Step 1 of 39, line 67: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff716071468 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff716077170     140699203236208        r8  0x6a71e0           6975968              * rip    0x7ff71607146c     <main+4>
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x40a3b0a271c9     71071787282889         cs     0x33               51
  rdx 0x69def0           6938352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff716077040
0x5ffe80:    0x0000000000000001    0x00007ff7160710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff716071468` and is now `0x7ff71607146c`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 39, line 68: `lea rcx, [Scores]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff71607146c <main+4>:    lea    rcx,[rip+0x1b8d]        # 0x7ff716073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff716077170     140699203236208        r8  0x6a71e0           6975968              * rip    0x7ff716071473     <main+11>
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x206              [ PF IF ]
* rcx 0x7ff716073000     140699203219456        r10 0x40a3b0a271c9     71071787282889         cs     0x33               51
  rdx 0x69def0           6938352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff716077040
0x5ffe80:    0x0000000000000001    0x00007ff7160710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff716073000` goes into `rcx`. This is the address of `Scores`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff716073000`. `rip` was `0x7ff71607146c` and is now `0x7ff716071473`. The instruction is 7 bytes long (`48 8d 0d 8d 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 39, line 69: `mov edx, 5`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff716071473 <main+11>:    mov    edx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ff716077170     140699203236208        r8  0x6a71e0           6975968              * rip    0x7ff716071478     <main+16>
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x206              [ PF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x40a3b0a271c9     71071787282889         cs     0x33               51
* rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff716077040
0x5ffe80:    0x0000000000000001    0x00007ff7160710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `5` into `edx`. That fills 4 bytes. Before, `edx` held `0x69def0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x69def0` and is now `0x5`. `rip` was `0x7ff716071473` and is now `0x7ff716071478`. The instruction is 5 bytes long (`ba 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 39, line 70: `call Highest`

*find it*

```text
(gdb) x/i $rip
=> 0x7ff716071478 <main+16>:    call   0x7ff716071450 <Highest.Highest_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff716077170     140699203236208        r8  0x6a71e0           6975968              * rip    0x7ff716071450     <Highest.Highest_St…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x206              [ PF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x40a3b0a271c9     71071787282889         cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71607147d`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Highest`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff716071478` and is now `0x7ff716071450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `7d 14 07 16 f7 7f 00 00`. As a number that is `0x7ff71607147d`.

#### Step 5 of 39, line 45: `mov eax, [rcx]`

*begin with the first number*

```text
(gdb) x/i $rip
=> 0x7ff716071450 <Highest.Highest_Start>:    mov    eax,DWORD PTR [rcx]
(gdb) x/4xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff716071452     <Highest.Highest_St…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x206              [ PF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x40a3b0a271c9     71071787282889         cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/4xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff716073000`. That is the address: `0x7ff716073000`. That is the place that we call `Scores`. It copies 4 bytes from the memory at `[rcx]` into `eax`. The number is 70 (in hex `0x46`). Before, `eax` held `0x16077170`. That old number is gone now. The memory at `[rcx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff716077170` and is now `0x46`. `rip` was `0x7ff716071450` and is now `0x7ff716071452`. The instruction is 2 bytes long (`8b 01`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff716073000` (`Scores`): `46 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 70 (in hex `0x46`).

#### Step 6 of 39, line 46: `xor r10d, r10d`

*begin at number 0*

```text
(gdb) x/i $rip
=> 0x7ff716071452 <Highest.Highest_Start+2>:    xor    r10d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff716071455     <Highest.Highest_Ne…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff716073000     140699203219456      * r10 0x0                0                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r10d`. Before, it held `0xb0a271c9`.
- **Registers:**  `r10` was `0x40a3b0a271c9` and is now `0x0`. `rip` was `0x7ff716071452` and is now `0x7ff716071455`. The instruction is 3 bytes long (`45 31 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 39, line 48: `cmp [rcx+r10*4], eax`

*compare with the highest so far*

```text
(gdb) x/i $rip
=> 0x7ff716071455 <Highest.Highest_Next>:    cmp    DWORD PTR [rcx+r10*4],eax
(gdb) x/4xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff716071459     <Highest.Highest_Ne…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x0                0                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/4xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff716073000` and `r10` holds `0`. It calculates `rcx+r10*4` and gets `0x7ff716073000`. That is the place that we call `Scores`. `cmp` compares the memory at `[rcx+r10*4]`, which holds 70 (in hex `0x46`), with `eax`, which holds 70 (in hex `0x46`). Secretly it subtracts: 70 − 70 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff716071455` and is now `0x7ff716071459`. The instruction is 4 bytes long (`42 39 04 91`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff716073000` (`Scores`): `46 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 70 (in hex `0x46`).

#### Step 8 of 39, line 49: `jle .Highest_Skip`

*branch if it is not higher*

```text
(gdb) x/i $rip
=> 0x7ff716071459 <Highest.Highest_Next+4>:    jle    0x7ff71607145f <Highest.Highest_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff71607145f     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x0                0                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff716071459` and is now `0x7ff71607145f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 39, line 52: `inc r10d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff71607145f <Highest.Highest_Skip>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff716071462     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x202              [ IF ]
  rcx 0x7ff716073000     140699203219456      * r10 0x1                1                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r10` was `0x0` and is now `0x1`. `rip` was `0x7ff71607145f` and is now `0x7ff716071462`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 39, line 53: `cmp r10d, edx`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff716071462 <Highest.Highest_Skip+3>:    cmp    r10d,edx
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff716071465     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x1                1                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `1`, with `edx`, which holds `5`. Secretly it subtracts: 1 − 5 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff716071462` and is now `0x7ff716071465`. The instruction is 3 bytes long (`41 39 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 39, line 54: `jl .Highest_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff716071465 <Highest.Highest_Skip+6>:    jl     0x7ff716071455 <Highest.Highest_Next>
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff716071455     <Highest.Highest_Ne…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x1                1                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff716071465` and is now `0x7ff716071455`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 39, line 48: `cmp [rcx+r10*4], eax`

*compare with the highest so far*

```text
(gdb) x/i $rip
=> 0x7ff716071455 <Highest.Highest_Next>:    cmp    DWORD PTR [rcx+r10*4],eax
(gdb) x/4xb 0x7ff716073004
0x7ff716073004 <__data_start__+4>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff716071459     <Highest.Highest_Ne…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x1                1                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/4xb 0x7ff716073004
0x7ff716073004 <__data_start__+4>:    0x14    0x00    0x00    0x00
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff716073000` and `r10` holds `1`. It calculates `rcx+r10*4` and gets `0x7ff716073004`. That is the place that we call `Scores+4`. `cmp` compares the memory at `[rcx+r10*4]`, which holds 20 (in hex `0x14`), with `eax`, which holds 70 (in hex `0x46`). Secretly it subtracts: 20 − 70 = -50. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff716071455` and is now `0x7ff716071459`. The instruction is 4 bytes long (`42 39 04 91`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff716073004` (`Scores+4`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 13 of 39, line 49: `jle .Highest_Skip`

*branch if it is not higher*

```text
(gdb) x/i $rip
=> 0x7ff716071459 <Highest.Highest_Next+4>:    jle    0x7ff71607145f <Highest.Highest_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff71607145f     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x1                1                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff716071459` and is now `0x7ff71607145f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 39, line 52: `inc r10d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff71607145f <Highest.Highest_Skip>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff716071462     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x203              [ CF IF ]
  rcx 0x7ff716073000     140699203219456      * r10 0x2                2                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r10` was `0x1` and is now `0x2`. `rip` was `0x7ff71607145f` and is now `0x7ff716071462`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 39, line 53: `cmp r10d, edx`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff716071462 <Highest.Highest_Skip+3>:    cmp    r10d,edx
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff716071465     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x2                2                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `2`, with `edx`, which holds `5`. Secretly it subtracts: 2 − 5 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff716071462` and is now `0x7ff716071465`. The instruction is 3 bytes long (`41 39 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 39, line 54: `jl .Highest_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff716071465 <Highest.Highest_Skip+6>:    jl     0x7ff716071455 <Highest.Highest_Next>
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff716071455     <Highest.Highest_Ne…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x2                2                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff716071465` and is now `0x7ff716071455`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 39, line 48: `cmp [rcx+r10*4], eax`

*compare with the highest so far*

```text
(gdb) x/i $rip
=> 0x7ff716071455 <Highest.Highest_Next>:    cmp    DWORD PTR [rcx+r10*4],eax
(gdb) x/4xb 0x7ff716073008
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff716071459     <Highest.Highest_Ne…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x206              [ PF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x2                2                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/4xb 0x7ff716073008
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff716073000` and `r10` holds `2`. It calculates `rcx+r10*4` and gets `0x7ff716073008`. That is the place that we call `Scores+8`. `cmp` compares the memory at `[rcx+r10*4]`, which holds 90 (in hex `0x5a`), with `eax`, which holds 70 (in hex `0x46`). Secretly it subtracts: 90 − 70 = 20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff716071455` and is now `0x7ff716071459`. The instruction is 4 bytes long (`42 39 04 91`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff716073008` (`Scores+8`): `5a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 90 (in hex `0x5a`).

#### Step 18 of 39, line 49: `jle .Highest_Skip`

*branch if it is not higher*

```text
(gdb) x/i $rip
=> 0x7ff716071459 <Highest.Highest_Next+4>:    jle    0x7ff71607145f <Highest.Highest_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x6a71e0           6975968              * rip    0x7ff71607145b     <Highest.Highest_Ne…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x206              [ PF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x2                2                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff716071459` and is now `0x7ff71607145b`. The instruction is 2 bytes long (`7e 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 39, line 50: `mov eax, [rcx+r10*4]`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff71607145b <Highest.Highest_Next+6>:    mov    eax,DWORD PTR [rcx+r10*4]
(gdb) x/4xb 0x7ff716073008
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff71607145f     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x206              [ PF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x2                2                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/4xb 0x7ff716073008
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff716073000` and `r10` holds `2`. It calculates `rcx+r10*4` and gets `0x7ff716073008`. That is the place that we call `Scores+8`. It copies 4 bytes from the memory at `[rcx+r10*4]` into `eax`. The number is 90 (in hex `0x5a`). Before, `eax` held 70 (in hex `0x46`). That old number is gone now. The memory at `[rcx+r10*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x46` and is now `0x5a`. `rip` was `0x7ff71607145b` and is now `0x7ff71607145f`. The instruction is 4 bytes long (`42 8b 04 91`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff716073008` (`Scores+8`): `5a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 90 (in hex `0x5a`).

#### Step 20 of 39, line 52: `inc r10d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff71607145f <Highest.Highest_Skip>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff716071462     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x206              [ PF IF ]
  rcx 0x7ff716073000     140699203219456      * r10 0x3                3                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r10` was `0x2` and is now `0x3`. `rip` was `0x7ff71607145f` and is now `0x7ff716071462`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 39, line 53: `cmp r10d, edx`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff716071462 <Highest.Highest_Skip+3>:    cmp    r10d,edx
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff716071465     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x3                3                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `3`, with `edx`, which holds `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff716071462` and is now `0x7ff716071465`. The instruction is 3 bytes long (`41 39 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 39, line 54: `jl .Highest_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff716071465 <Highest.Highest_Skip+6>:    jl     0x7ff716071455 <Highest.Highest_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff716071455     <Highest.Highest_Ne…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x3                3                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff716071465` and is now `0x7ff716071455`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 39, line 48: `cmp [rcx+r10*4], eax`

*compare with the highest so far*

```text
(gdb) x/i $rip
=> 0x7ff716071455 <Highest.Highest_Next>:    cmp    DWORD PTR [rcx+r10*4],eax
(gdb) x/4xb 0x7ff71607300c
0x7ff71607300c <__data_start__+12>:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff716071459     <Highest.Highest_Ne…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x3                3                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/4xb 0x7ff71607300c
0x7ff71607300c <__data_start__+12>:    0x28    0x00    0x00    0x00
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff716073000` and `r10` holds `3`. It calculates `rcx+r10*4` and gets `0x7ff71607300c`. That is the place that we call `Scores+12`. `cmp` compares the memory at `[rcx+r10*4]`, which holds 40 (in hex `0x28`), with `eax`, which holds 90 (in hex `0x5a`). Secretly it subtracts: 40 − 90 = -50. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff716071455` and is now `0x7ff716071459`. The instruction is 4 bytes long (`42 39 04 91`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71607300c` (`Scores+12`): `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 24 of 39, line 49: `jle .Highest_Skip`

*branch if it is not higher*

```text
(gdb) x/i $rip
=> 0x7ff716071459 <Highest.Highest_Next+4>:    jle    0x7ff71607145f <Highest.Highest_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff71607145f     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x3                3                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff716071459` and is now `0x7ff71607145f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 39, line 52: `inc r10d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff71607145f <Highest.Highest_Skip>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff716071462     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x203              [ CF IF ]
  rcx 0x7ff716073000     140699203219456      * r10 0x4                4                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r10` was `0x3` and is now `0x4`. `rip` was `0x7ff71607145f` and is now `0x7ff716071462`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 39, line 53: `cmp r10d, edx`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff716071462 <Highest.Highest_Skip+3>:    cmp    r10d,edx
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff716071465     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x4                4                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `4`, with `edx`, which holds `5`. Secretly it subtracts: 4 − 5 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff716071462` and is now `0x7ff716071465`. The instruction is 3 bytes long (`41 39 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 39, line 54: `jl .Highest_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff716071465 <Highest.Highest_Skip+6>:    jl     0x7ff716071455 <Highest.Highest_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff716071455     <Highest.Highest_Ne…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x4                4                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff716071465` and is now `0x7ff716071455`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 39, line 48: `cmp [rcx+r10*4], eax`

*compare with the highest so far*

```text
(gdb) x/i $rip
=> 0x7ff716071455 <Highest.Highest_Next>:    cmp    DWORD PTR [rcx+r10*4],eax
(gdb) x/4xb 0x7ff716073010
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff716071459     <Highest.Highest_Ne…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x4                4                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/4xb 0x7ff716073010
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff716073000` and `r10` holds `4`. It calculates `rcx+r10*4` and gets `0x7ff716073010`. That is the place that we call `Scores+16`. `cmp` compares the memory at `[rcx+r10*4]`, which holds 60 (in hex `0x3c`), with `eax`, which holds 90 (in hex `0x5a`). Secretly it subtracts: 60 − 90 = -30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff716071455` and is now `0x7ff716071459`. The instruction is 4 bytes long (`42 39 04 91`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` **`AF=0`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff716073010` (`Scores+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 29 of 39, line 49: `jle .Highest_Skip`

*branch if it is not higher*

```text
(gdb) x/i $rip
=> 0x7ff716071459 <Highest.Highest_Next+4>:    jle    0x7ff71607145f <Highest.Highest_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff71607145f     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x4                4                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff716071459` and is now `0x7ff71607145f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 39, line 52: `inc r10d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff71607145f <Highest.Highest_Skip>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff716071462     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x207              [ CF PF IF ]
  rcx 0x7ff716073000     140699203219456      * r10 0x5                5                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `r10` was `0x4` and is now `0x5`. `rip` was `0x7ff71607145f` and is now `0x7ff716071462`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 39, line 53: `cmp r10d, edx`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff716071462 <Highest.Highest_Skip+3>:    cmp    r10d,edx
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff716071465     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x5                5                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `5`, with `edx`, which holds `5`. Secretly it subtracts: 5 − 5 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff716071462` and is now `0x7ff716071465`. The instruction is 3 bytes long (`41 39 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 39, line 54: `jl .Highest_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff716071465 <Highest.Highest_Skip+6>:    jl     0x7ff716071455 <Highest.Highest_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff716071467     <Highest.Highest_Sk…
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x5                5                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71607147d    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff716077040    0x0000000000000001
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff716071465` and is now `0x7ff716071467`. The instruction is 2 bytes long (`7c ee`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 39, line 55: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff716071467 <Highest.Highest_Skip+8>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff71607147d     <main+21>
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x5                5                      cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff716077040
0x5ffe80:    0x0000000000000001    0x00007ff7160710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71607147d`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff716071467` and is now `0x7ff71607147d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `7d 14 07 16 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 34 of 39, line 71: `mov edx, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x7ff71607147d <main+21>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff71607147f     <main+23>
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff716073000     140699203219456        r10 0x5                5                      cs     0x33               51
* rdx 0x5a               90                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff716077040
0x5ffe80:    0x0000000000000001    0x00007ff7160710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 90 (in hex `0x5a`). Before, `edx` held `5`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x5` and is now `0x5a`. `rip` was `0x7ff71607147d` and is now `0x7ff71607147f`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 39, line 72: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71607147f <main+23>:    lea    rcx,[rip+0x1b8e]        # 0x7ff716073014 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x6a71e0           6975968              * rip    0x7ff716071486     <main+30>
  rbx 0x7ff716077040     140699203235904        r9  0x6a36f8           6960888                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff716073014     140699203219476        r10 0x5                5                      cs     0x33               51
  rdx 0x5a               90                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff716077040
0x5ffe80:    0x0000000000000001    0x00007ff7160710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff716073014` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ff716073000` and is now `0x7ff716073014`. `rip` was `0x7ff71607147f` and is now `0x7ff716071486`. The instruction is 7 bytes long (`48 8d 0d 8e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 39, line 73: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff716071486 <main+30>:    call   0x7ff7160725e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x12               18                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71607148b     <main.main_Pop_Regi…
  rbx 0x7ff716077040     140699203235904      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000005a
0x5ffe70:    0x00000000006a71e0    0x00000000006a36f8
0x5ffe80:    0x0000000000000001    0x00007ff7160710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 18 (in hex `0x12`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5a` and is now `0x12`. `rcx` was `0x7ff716073014` and is now `0x5ffdb0`. `rdx` was `0x5a` and is now `0x10000`. `r8` was `0x6a71e0` and is now `0x7ffffffffffffffc`. `r9` was `0x6a36f8` and is now `0x2042`. `r10` was `0x5` and is now `0x5ffa7e`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff716071486` and is now `0x7ff71607148b`. The instruction is 5 bytes long (`e8 55 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 39, line 75: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff71607148b <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71607148d     <main.main_Pop_Regi…
  rbx 0x7ff716077040     140699203235904        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000005a
0x5ffe70:    0x00000000006a71e0    0x00000000006a36f8
0x5ffe80:    0x0000000000000001    0x00007ff7160710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 18 (in hex `0x12`).
- **Registers:**  `rax` was `0x12` and is now `0x0`. `rip` was `0x7ff71607148b` and is now `0x7ff71607148d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 39, line 76: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff71607148d <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff716071491     <main.main_Pop_Regi…
  rbx 0x7ff716077040     140699203235904        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7160710c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7160714a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff71607148d` and is now `0x7ff716071491`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 39 of 39, line 77: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff716071491 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7160710c9     <__tmainCRTStartup+…
  rbx 0x7ff716077040     140699203235904        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x69def0           6938352                es     0x2b               43
  rbp 0x7ff716077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x69de70           6938224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7160714a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/39xb 0x7ff716073000
0x7ff716073000 <__data_start__>:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff716073008 <__data_start__+8>:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff716073010 <__data_start__+16>:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x7ff716073018 <Text+4>:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x7ff716073020 <Text+12>:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7160710c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff716071491` and is now `0x7ff7160710c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 07 16 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `grid.asm`: the source code

```nasm
;
; FILE: grid.asm
;
; DESCRIPTION:
; A map with rows and columns in one long list.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

WIDTH                         equ 8                             ; places in one row

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Map:
  db        "########"                                          ; row 0
  db        "#..#...#"                                          ; row 1
  db        "#..#...#"                                          ; row 2
  db        "#......#"                                          ; row 3
  db        "########"                                          ; row 4
Text:
  db        "column %d, row %d: %c", 10, 0                      ; line for one place

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads one place of the map.
;
; @details Every row above has WIDTH places. So row times WIDTH comes first.
;
; @param   ecx  the column
; @param   edx  the row
; @retval  eax  the letter of the place
;
Tile_At:
.Tile_At_Load:
  imul      eax, edx, WIDTH                                     ; places in all rows above
  add       eax, ecx                                            ; add the column
  lea       r10, [Map]                                          ; load address of the map
  movzx     eax, byte [r10+rax]                                 ; load the letter
  ret                                                           ; return to caller

;
; @brief   Shows one place of the map.
;
; @details It keeps both numbers over the call.
;
; @param   ecx  the column
; @param   edx  the row
; @retval  None
;
Show_Tile:
.Show_Tile_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the column
  mov       r12d, edx                                           ; keep the row
  call      Tile_At                                             ; load the letter
  mov       r9d, eax                                            ; load the letter
  mov       r8d, r12d                                           ; load the row
  mov       edx, ebx                                            ; load the column
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.Show_Tile_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks for two places.
;
; @details The first one is a wall, the second one is free.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 3                                              ; column 3
  mov       edx, 2                                              ; row 2
  call      Show_Tile                                           ; show it
  mov       ecx, 5                                              ; column 5
  mov       edx, 3                                              ; row 3
  call      Show_Tile                                           ; show it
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
| 15       | `extern putchar`                    | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `WIDTH equ 8`                       | It gives a number a name: `WIDTH` means `8` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`                     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Map:`                              | A name for the memory that follows. In the code, `Map` is the address of its first byte, and `[Map]` is what lies there. |
| 27       | `db "########"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 28       | `db "#..#...#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 29       | `db "#..#...#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 30       | `db "#......#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 31       | `db "########"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 32       | `Text:`                             | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 33       | `db "column %d, row %d: %c", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 39       | `section .text`                     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 50       | `Tile_At:`                          | The function `Tile_At` begins here. What it does: Loads one place of the map. |
| 51       | `.Tile_At_Load:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Tile_At_Load`. |
| 52       | `imul eax, edx, WIDTH`              | It multiplies the number in `edx` by the number `WIDTH` (that is 8) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 53       | `add eax, ecx`                      | It adds the number in `ecx` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 54       | `lea r10, [Map]`                    | It works out the address of `Map` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `movzx eax, byte [r10+rax]`         | It copies the number in memory at the address in `r10` plus `rax` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 56       | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 67       | `Show_Tile:`                        | The function `Show_Tile` begins here. What it does: Shows one place of the map. |
| 68       | `.Show_Tile_Push_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Tile_Push_Registers`. |
| 69       | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 70       | `push r12`                          | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 71       | `sub rsp, 40`                       | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 72       | `mov ebx, ecx`                      | It copies the number in `ecx` into `ebx`. `ecx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 73       | `mov r12d, edx`                     | It copies the number in `edx` into `r12d`. `edx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 74       | `call Tile_At`                      | It calls the function `Tile_At`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Tile_At`. When `Tile_At` is done, its `ret` comes back to the next line. What `Tile_At` does: Loads one place of the map. |
| 75       | `mov r9d, eax`                      | It copies the number in `eax` into `r9d`. `eax` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 76       | `mov r8d, r12d`                     | It copies the number in `r12d` into `r8d`. `r12d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 77       | `mov edx, ebx`                      | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 78       | `lea rcx, [Text]`                   | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 79       | `call printf`                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 80       | `.Show_Tile_Pop_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Tile_Pop_Registers`. |
| 81       | `add rsp, 40`                       | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 82       | `pop r12`                           | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 83       | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 84       | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 94       | `main:`                             | The function `main` begins here. What it does: Asks for two places. |
| 95       | `.main_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 96       | `sub rsp, 40`                       | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 97       | `mov ecx, 3`                        | It puts the number 3 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 98       | `mov edx, 2`                        | It puts the number 2 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 99       | `call Show_Tile`                    | It calls the function `Show_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Tile`. When `Show_Tile` is done, its `ret` comes back to the next line. What `Show_Tile` does: Shows one place of the map. |
| 100      | `mov ecx, 5`                        | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 101      | `mov edx, 3`                        | It puts the number 3 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 102      | `call Show_Tile`                    | It calls the function `Show_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Tile`. When `Show_Tile` is done, its `ret` comes back to the next line. What `Show_Tile` does: Shows one place of the map. |
| 103      | `.main_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 104      | `xor eax, eax`                      | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 105      | `add rsp, 40`                       | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 106      | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `grid` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK047
PS> nasm -f win64 grid.asm
PS> gcc grid.obj -o grid.exe
PS> gdb -q .\grid.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff609a2148f in main ()
(gdb) x/i $rip
=> 0x7ff609a2148f <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 47 grid
```

#### Step 1 of 50, line 96: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff609a2148f <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff609a27170     140694700323184        r8  0x647190           6582672              * rip    0x7ff609a21493     <main+4>
  rbx 0x7ff609a27040     140694700322880        r9  0x643618           6567448                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x91cc08ea60b8     160305508933816        cs     0x33               51
  rdx 0x63af90           6533008                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff609a27040
0x5ffe80:    0x0000000000000001    0x00007ff609a210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff609a2148f` and is now `0x7ff609a21493`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 50, line 97: `mov ecx, 3`

*column 3*

```text
(gdb) x/i $rip
=> 0x7ff609a21493 <main+4>:    mov    ecx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ff609a27170     140694700323184        r8  0x647190           6582672              * rip    0x7ff609a21498     <main+9>
  rbx 0x7ff609a27040     140694700322880        r9  0x643618           6567448                eflags 0x206              [ PF IF ]
* rcx 0x3                3                      r10 0x91cc08ea60b8     160305508933816        cs     0x33               51
  rdx 0x63af90           6533008                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff609a27040
0x5ffe80:    0x0000000000000001    0x00007ff609a210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number `3` into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x3`. `rip` was `0x7ff609a21493` and is now `0x7ff609a21498`. The instruction is 5 bytes long (`b9 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 50, line 98: `mov edx, 2`

*row 2*

```text
(gdb) x/i $rip
=> 0x7ff609a21498 <main+9>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff609a27170     140694700323184        r8  0x647190           6582672              * rip    0x7ff609a2149d     <main+14>
  rbx 0x7ff609a27040     140694700322880        r9  0x643618           6567448                eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x91cc08ea60b8     160305508933816        cs     0x33               51
* rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff609a27040
0x5ffe80:    0x0000000000000001    0x00007ff609a210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0x63af90`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x63af90` and is now `0x2`. `rip` was `0x7ff609a21498` and is now `0x7ff609a2149d`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 50, line 99: `call Show_Tile`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff609a2149d <main+14>:    call   0x7ff609a21462 <Show_Tile.Show_Tile_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff609a27170     140694700323184        r8  0x647190           6582672              * rip    0x7ff609a21462     <Show_Tile.Show_Til…
  rbx 0x7ff609a27040     140694700322880        r9  0x643618           6567448                eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x91cc08ea60b8     160305508933816        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff609a214a2    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff609a27040    0x0000000000000001
0x5ffe88:    0x00007ff609a210c9    0x00007ff600000002
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff609a214a2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Tile`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff609a2149d` and is now `0x7ff609a21462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `a2 14 a2 09 f6 7f 00 00`. As a number that is `0x7ff609a214a2`.

#### Step 5 of 50, line 69: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff609a21462 <Show_Tile.Show_Tile_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff609a27170     140694700323184        r8  0x647190           6582672              * rip    0x7ff609a21463     <Show_Tile.Show_Til…
  rbx 0x7ff609a27040     140694700322880        r9  0x643618           6567448                eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x91cc08ea60b8     160305508933816        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214a2
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff609a27040
0x5ffe80:    0x0000000000000001    0x00007ff609a210c9
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff609a27040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff609a21462` and is now `0x7ff609a21463`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 a2 09 f6 7f 00 00`. As a number that is `0x7ff609a27040`.

#### Step 6 of 50, line 70: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff609a21463 <Show_Tile.Show_Tile_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff609a27170     140694700323184        r8  0x647190           6582672              * rip    0x7ff609a21465     <Show_Tile.Show_Til…
  rbx 0x7ff609a27040     140694700322880        r9  0x643618           6567448                eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x91cc08ea60b8     160305508933816        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
0x5ffe58:    0x00007ff609a214a2    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff609a27040    0x0000000000000001
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff609a21463` and is now `0x7ff609a21465`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 7 of 50, line 71: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff609a21465 <Show_Tile.Show_Tile_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff609a27170     140694700323184        r8  0x647190           6582672              * rip    0x7ff609a21469     <Show_Tile.Show_Til…
  rbx 0x7ff609a27040     140694700322880        r9  0x643618           6567448              * eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x91cc08ea60b8     160305508933816        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214a2
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff609a21465` and is now `0x7ff609a21469`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 50, line 72: `mov ebx, ecx`

*keep the column*

```text
(gdb) x/i $rip
=> 0x7ff609a21469 <Show_Tile.Show_Tile_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff609a27170     140694700323184        r8  0x647190           6582672              * rip    0x7ff609a2146b     <Show_Tile.Show_Til…
* rbx 0x3                3                      r9  0x643618           6567448                eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x91cc08ea60b8     160305508933816        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214a2
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `3`. Before, `ebx` held `0x9a27040`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff609a27040` and is now `0x3`. `rip` was `0x7ff609a21469` and is now `0x7ff609a2146b`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 50, line 73: `mov r12d, edx`

*keep the row*

```text
(gdb) x/i $rip
=> 0x7ff609a2146b <Show_Tile.Show_Tile_Push_Registers+9>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff609a27170     140694700323184        r8  0x647190           6582672              * rip    0x7ff609a2146e     <Show_Tile.Show_Til…
  rbx 0x3                3                      r9  0x643618           6567448                eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x91cc08ea60b8     160305508933816        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214a2
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is `2`. Before, `r12d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x7ff609a2146b` and is now `0x7ff609a2146e`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 50, line 74: `call Tile_At`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff609a2146e <Show_Tile.Show_Tile_Push_Registers+12>:    call   0x7ff609a21450 <Tile_At.Tile_At_Load>
(gdb) stepi
(gdb) info registers
  rax 0x7ff609a27170     140694700323184        r8  0x647190           6582672              * rip    0x7ff609a21450     <Tile_At.Tile_At_Lo…
  rbx 0x3                3                      r9  0x643618           6567448                eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x91cc08ea60b8     160305508933816        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe18           0x5ffe18               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff609a21473    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff609a21473`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Tile_At`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe18`. `rip` was `0x7ff609a2146e` and is now `0x7ff609a21450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe18`, holds `73 14 a2 09 f6 7f 00 00`. As a number that is `0x7ff609a21473`.

#### Step 11 of 50, line 52: `imul eax, edx, WIDTH`

*places in all rows above*

```text
(gdb) x/i $rip
=> 0x7ff609a21450 <Tile_At.Tile_At_Load>:    imul   eax,edx,0x8
(gdb) stepi
(gdb) info registers
* rax 0x10               16                     r8  0x647190           6582672              * rip    0x7ff609a21453     <Tile_At.Tile_At_Lo…
  rbx 0x3                3                      r9  0x643618           6567448                eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x91cc08ea60b8     160305508933816        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff609a21473    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It multiplies with a sign: 2 × 8 = 16. The result goes into `eax`.
- **Registers:**  `rax` was `0x7ff609a27170` and is now `0x10`. `rip` was `0x7ff609a21450` and is now `0x7ff609a21453`. The instruction is 3 bytes long (`6b c2 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 50, line 53: `add eax, ecx`

*add the column*

```text
(gdb) x/i $rip
=> 0x7ff609a21453 <Tile_At.Tile_At_Load+3>:    add    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x13               19                     r8  0x647190           6582672              * rip    0x7ff609a21455     <Tile_At.Tile_At_Lo…
  rbx 0x3                3                      r9  0x643618           6567448                eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x91cc08ea60b8     160305508933816        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff609a21473    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `eax` held 16 (in hex `0x10`). `ecx` holds `3`. The processor calculates 16 + 3 = 19 and puts the result into `eax`.
- **Registers:**  `rax` was `0x10` and is now `0x13`. `rip` was `0x7ff609a21453` and is now `0x7ff609a21455`. The instruction is 2 bytes long (`01 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 50, line 54: `lea r10, [Map]`

*load address of the map*

```text
(gdb) x/i $rip
=> 0x7ff609a21455 <Tile_At.Tile_At_Load+5>:    lea    r10,[rip+0x1ba4]        # 0x7ff609a23000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x647190           6582672              * rip    0x7ff609a2145c     <Tile_At.Tile_At_Lo…
  rbx 0x3                3                      r9  0x643618           6567448                eflags 0x202              [ IF ]
  rcx 0x3                3                    * r10 0x7ff609a23000     140694700306432        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff609a21473    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff609a23000` goes into `r10`. This is the address of `Map`.
- **Registers:**  `r10` was `0x91cc08ea60b8` and is now `0x7ff609a23000`. `rip` was `0x7ff609a21455` and is now `0x7ff609a2145c`. The instruction is 7 bytes long (`4c 8d 15 a4 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 50, line 55: `movzx eax, byte [r10+rax]`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff609a2145c <Tile_At.Tile_At_Load+12>:    movzx  eax,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0x7ff609a23013
0x7ff609a23013 <__data_start__+19>:    0x23
(gdb) stepi
(gdb) info registers
* rax 0x23               35                     r8  0x647190           6582672              * rip    0x7ff609a21461     <Tile_At.Tile_At_Lo…
  rbx 0x3                3                      r9  0x643618           6567448                eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff609a23000     140694700306432        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff609a21473    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
(gdb) x/1xb 0x7ff609a23013
0x7ff609a23013 <__data_start__+19>:    0x23
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff609a23000` and `rax` holds 19 (in hex `0x13`). It calculates `r10+rax` and gets `0x7ff609a23013`. That is the place that we call `Map+19`. It takes the small number 35 (in hex `0x23`) from the memory at `[r10+rax]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 35 (in hex `0x23`).
- **Registers:**  `rax` was `0x13` and is now `0x23`. `rip` was `0x7ff609a2145c` and is now `0x7ff609a21461`. The instruction is 5 bytes long (`41 0f b6 04 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff609a23013` (`Map+19`): `23`. The lowest byte stands first. Reading does not change them.

#### Step 15 of 50, line 56: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff609a21461 <Tile_At.Tile_At_Load+17>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r8  0x647190           6582672              * rip    0x7ff609a21473     <Show_Tile.Show_Til…
  rbx 0x3                3                      r9  0x643618           6567448                eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff609a23000     140694700306432        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214a2
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff609a21473`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe18` and is now `0x5ffe20`. `rip` was `0x7ff609a21461` and is now `0x7ff609a21473`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe18`. There stood `73 14 a2 09 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 50, line 75: `mov r9d, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff609a21473 <Show_Tile.Show_Tile_Push_Registers+17>:    mov    r9d,eax
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r8  0x647190           6582672              * rip    0x7ff609a21476     <Show_Tile.Show_Til…
  rbx 0x3                3                    * r9  0x23               35                     eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff609a23000     140694700306432        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214a2
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r9d`. The number is 35 (in hex `0x23`). Before, `r9d` held `0x643618`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x643618` and is now `0x23`. `rip` was `0x7ff609a21473` and is now `0x7ff609a21476`. The instruction is 3 bytes long (`41 89 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 50, line 76: `mov r8d, r12d`

*load the row*

```text
(gdb) x/i $rip
=> 0x7ff609a21476 <Show_Tile.Show_Tile_Push_Registers+20>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x23               35                   * r8  0x2                2                    * rip    0x7ff609a21479     <Show_Tile.Show_Til…
  rbx 0x3                3                      r9  0x23               35                     eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff609a23000     140694700306432        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214a2
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `2`. Before, `r8d` held `0x647190`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x647190` and is now `0x2`. `rip` was `0x7ff609a21476` and is now `0x7ff609a21479`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 50, line 77: `mov edx, ebx`

*load the column*

```text
(gdb) x/i $rip
=> 0x7ff609a21479 <Show_Tile.Show_Tile_Push_Registers+23>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r8  0x2                2                    * rip    0x7ff609a2147b     <Show_Tile.Show_Til…
  rbx 0x3                3                      r9  0x23               35                     eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff609a23000     140694700306432        cs     0x33               51
* rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214a2
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `3`. Before, `edx` held `2`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x2` and is now `0x3`. `rip` was `0x7ff609a21479` and is now `0x7ff609a2147b`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 50, line 78: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff609a2147b <Show_Tile.Show_Tile_Push_Registers+25>:    lea    rcx,[rip+0x1ba6]        # 0x7ff609a23028 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r8  0x2                2                    * rip    0x7ff609a21482     <Show_Tile.Show_Til…
  rbx 0x3                3                      r9  0x23               35                     eflags 0x202              [ IF ]
* rcx 0x7ff609a23028     140694700306472        r10 0x7ff609a23000     140694700306432        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214a2
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff609a23028` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x3` and is now `0x7ff609a23028`. `rip` was `0x7ff609a2147b` and is now `0x7ff609a21482`. The instruction is 7 bytes long (`48 8d 0d a6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 50, line 79: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff609a21482 <Show_Tile.Show_Tile_Push_Registers+32>:    call   0x7ff609a22600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a21487     <Show_Tile.Show_Til…
  rbx 0x3                3                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ff840           6289472                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000003
0x5ffe30:    0x0000000000000002    0x0000000000000023
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214a2
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x23` and is now `0x13`. `rcx` was `0x7ff609a23028` and is now `0x5ffd70`. `rdx` was `0x3` and is now `0x10000`. `r8` was `0x2` and is now `0x7ffffffffffffffc`. `r9` was `0x23` and is now `0x2042`. `r10` was `0x7ff609a23000` and is now `0x5ff840`. `r11` was `0x5ffe88` and is now `0x5ffc70`. `rip` was `0x7ff609a21482` and is now `0x7ff609a21487`. The instruction is 5 bytes long (`e8 79 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 50, line 81: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff609a21487 <Show_Tile.Show_Tile_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a2148b     <Show_Tile.Show_Til…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
0x5ffe58:    0x00007ff609a214a2    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff609a27040    0x0000000000000001
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff609a21487` and is now `0x7ff609a2148b`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 50, line 82: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff609a2148b <Show_Tile.Show_Tile_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a2148d     <Show_Tile.Show_Til…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214a2
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff609a27040
0x5ffe80:    0x0000000000000001    0x00007ff609a210c9
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x2` and is now `0x1`. `rip` was `0x7ff609a2148b` and is now `0x7ff609a2148d`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 50, line 83: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff609a2148d <Show_Tile.Show_Tile_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a2148e     <Show_Tile.Show_Til…
* rbx 0x7ff609a27040     140694700322880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff609a214a2    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff609a27040    0x0000000000000001
0x5ffe88:    0x00007ff609a210c9    0x00007ff600000002
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff609a27040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x3` and is now `0x7ff609a27040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff609a2148d` and is now `0x7ff609a2148e`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 a2 09 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 50, line 84: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff609a2148e <Show_Tile.Show_Tile_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a214a2     <main+19>
  rbx 0x7ff609a27040     140694700322880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff609a27040
0x5ffe80:    0x0000000000000001    0x00007ff609a210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff609a214a2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff609a2148e` and is now `0x7ff609a214a2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `a2 14 a2 09 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 50, line 100: `mov ecx, 5`

*column 5*

```text
(gdb) x/i $rip
=> 0x7ff609a214a2 <main+19>:    mov    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a214a7     <main+24>
  rbx 0x7ff609a27040     140694700322880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5                5                      r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff609a27040
0x5ffe80:    0x0000000000000001    0x00007ff609a210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number `5` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd70`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x5`. `rip` was `0x7ff609a214a2` and is now `0x7ff609a214a7`. The instruction is 5 bytes long (`b9 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 50, line 101: `mov edx, 3`

*row 3*

```text
(gdb) x/i $rip
=> 0x7ff609a214a7 <main+24>:    mov    edx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a214ac     <main+29>
  rbx 0x7ff609a27040     140694700322880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x5ff840           6289472                cs     0x33               51
* rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff609a27040
0x5ffe80:    0x0000000000000001    0x00007ff609a210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number `3` into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3`. `rip` was `0x7ff609a214a7` and is now `0x7ff609a214ac`. The instruction is 5 bytes long (`ba 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 50, line 102: `call Show_Tile`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff609a214ac <main+29>:    call   0x7ff609a21462 <Show_Tile.Show_Tile_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a21462     <Show_Tile.Show_Til…
  rbx 0x7ff609a27040     140694700322880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff609a214b1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff609a27040    0x0000000000000001
0x5ffe88:    0x00007ff609a210c9    0x00007ff600000002
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff609a214b1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Tile`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff609a214ac` and is now `0x7ff609a21462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `b1 14 a2 09 f6 7f 00 00`. As a number that is `0x7ff609a214b1`.

#### Step 28 of 50, line 69: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff609a21462 <Show_Tile.Show_Tile_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a21463     <Show_Tile.Show_Til…
  rbx 0x7ff609a27040     140694700322880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214b1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff609a27040
0x5ffe80:    0x0000000000000001    0x00007ff609a210c9
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff609a27040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff609a21462` and is now `0x7ff609a21463`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 a2 09 f6 7f 00 00`. As a number that is `0x7ff609a27040`.

#### Step 29 of 50, line 70: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff609a21463 <Show_Tile.Show_Tile_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a21465     <Show_Tile.Show_Til…
  rbx 0x7ff609a27040     140694700322880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
0x5ffe58:    0x00007ff609a214b1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff609a27040    0x0000000000000001
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff609a21463` and is now `0x7ff609a21465`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 30 of 50, line 71: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff609a21465 <Show_Tile.Show_Tile_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a21469     <Show_Tile.Show_Til…
  rbx 0x7ff609a27040     140694700322880        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5                5                      r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000003
0x5ffe30:    0x0000000000000002    0x0000000000000023
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214b1
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff609a21465` and is now `0x7ff609a21469`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 31 of 50, line 72: `mov ebx, ecx`

*keep the column*

```text
(gdb) x/i $rip
=> 0x7ff609a21469 <Show_Tile.Show_Tile_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a2146b     <Show_Tile.Show_Til…
* rbx 0x5                5                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5                5                      r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000003
0x5ffe30:    0x0000000000000002    0x0000000000000023
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214b1
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `5`. Before, `ebx` held `0x9a27040`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff609a27040` and is now `0x5`. `rip` was `0x7ff609a21469` and is now `0x7ff609a2146b`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 50, line 73: `mov r12d, edx`

*keep the row*

```text
(gdb) x/i $rip
=> 0x7ff609a2146b <Show_Tile.Show_Tile_Push_Registers+9>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a2146e     <Show_Tile.Show_Til…
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5                5                      r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000003
0x5ffe30:    0x0000000000000002    0x0000000000000023
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214b1
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is `3`. Before, `r12d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x3`. `rip` was `0x7ff609a2146b` and is now `0x7ff609a2146e`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 50, line 74: `call Tile_At`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff609a2146e <Show_Tile.Show_Tile_Push_Registers+12>:    call   0x7ff609a21450 <Tile_At.Tile_At_Load>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a21450     <Tile_At.Tile_At_Lo…
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5                5                      r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe18           0x5ffe18               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff609a21473    0x00000000005ffe90
0x5ffe28:    0x0000000000000003    0x0000000000000002
0x5ffe38:    0x0000000000000023    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff609a21473`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Tile_At`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe18`. `rip` was `0x7ff609a2146e` and is now `0x7ff609a21450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe18`, holds `73 14 a2 09 f6 7f 00 00`. As a number that is `0x7ff609a21473`.

#### Step 34 of 50, line 52: `imul eax, edx, WIDTH`

*places in all rows above*

```text
(gdb) x/i $rip
=> 0x7ff609a21450 <Tile_At.Tile_At_Load>:    imul   eax,edx,0x8
(gdb) stepi
(gdb) info registers
* rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a21453     <Tile_At.Tile_At_Lo…
  rbx 0x5                5                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff609a21473    0x00000000005ffe90
0x5ffe28:    0x0000000000000003    0x0000000000000002
0x5ffe38:    0x0000000000000023    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It multiplies with a sign: 3 × 8 = 24. The result goes into `eax`.
- **Registers:**  `rax` was `0x13` and is now `0x18`. `rip` was `0x7ff609a21450` and is now `0x7ff609a21453`. The instruction is 3 bytes long (`6b c2 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 50, line 53: `add eax, ecx`

*add the column*

```text
(gdb) x/i $rip
=> 0x7ff609a21453 <Tile_At.Tile_At_Load+3>:    add    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x1d               29                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a21455     <Tile_At.Tile_At_Lo…
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x5ff840           6289472                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff609a21473    0x00000000005ffe90
0x5ffe28:    0x0000000000000003    0x0000000000000002
0x5ffe38:    0x0000000000000023    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `eax` held 24 (in hex `0x18`). `ecx` holds `5`. The processor calculates 24 + 5 = 29 and puts the result into `eax`.
- **Registers:**  `rax` was `0x18` and is now `0x1d`. `rip` was `0x7ff609a21453` and is now `0x7ff609a21455`. The instruction is 2 bytes long (`01 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 50, line 54: `lea r10, [Map]`

*load address of the map*

```text
(gdb) x/i $rip
=> 0x7ff609a21455 <Tile_At.Tile_At_Load+5>:    lea    r10,[rip+0x1ba4]        # 0x7ff609a23000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x1d               29                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a2145c     <Tile_At.Tile_At_Lo…
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5                5                    * r10 0x7ff609a23000     140694700306432        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff609a21473    0x00000000005ffe90
0x5ffe28:    0x0000000000000003    0x0000000000000002
0x5ffe38:    0x0000000000000023    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff609a23000` goes into `r10`. This is the address of `Map`.
- **Registers:**  `r10` was `0x5ff840` and is now `0x7ff609a23000`. `rip` was `0x7ff609a21455` and is now `0x7ff609a2145c`. The instruction is 7 bytes long (`4c 8d 15 a4 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 50, line 55: `movzx eax, byte [r10+rax]`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff609a2145c <Tile_At.Tile_At_Load+12>:    movzx  eax,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0x7ff609a2301d
0x7ff609a2301d <__data_start__+29>:    0x2e
(gdb) stepi
(gdb) info registers
* rax 0x2e               46                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a21461     <Tile_At.Tile_At_Lo…
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x7ff609a23000     140694700306432        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff609a21473    0x00000000005ffe90
0x5ffe28:    0x0000000000000003    0x0000000000000002
0x5ffe38:    0x0000000000000023    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff609a27040
(gdb) x/1xb 0x7ff609a2301d
0x7ff609a2301d <__data_start__+29>:    0x2e
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff609a23000` and `rax` holds 29 (in hex `0x1d`). It calculates `r10+rax` and gets `0x7ff609a2301d`. That is the place that we call `Map+29`. It takes the small number 46 (in hex `0x2e`) from the memory at `[r10+rax]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 46 (in hex `0x2e`).
- **Registers:**  `rax` was `0x1d` and is now `0x2e`. `rip` was `0x7ff609a2145c` and is now `0x7ff609a21461`. The instruction is 5 bytes long (`41 0f b6 04 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff609a2301d` (`Map+29`): `2e`. The lowest byte stands first. Reading does not change them.

#### Step 38 of 50, line 56: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff609a21461 <Tile_At.Tile_At_Load+17>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2e               46                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a21473     <Show_Tile.Show_Til…
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x7ff609a23000     140694700306432        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000003
0x5ffe30:    0x0000000000000002    0x0000000000000023
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214b1
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff609a21473`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe18` and is now `0x5ffe20`. `rip` was `0x7ff609a21461` and is now `0x7ff609a21473`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe18`. There stood `73 14 a2 09 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 39 of 50, line 75: `mov r9d, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff609a21473 <Show_Tile.Show_Tile_Push_Registers+17>:    mov    r9d,eax
(gdb) stepi
(gdb) info registers
  rax 0x2e               46                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff609a21476     <Show_Tile.Show_Til…
  rbx 0x5                5                    * r9  0x2e               46                     eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x7ff609a23000     140694700306432        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000003
0x5ffe30:    0x0000000000000002    0x0000000000000023
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214b1
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r9d`. The number is 46 (in hex `0x2e`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x2e`. `rip` was `0x7ff609a21473` and is now `0x7ff609a21476`. The instruction is 3 bytes long (`41 89 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 50, line 76: `mov r8d, r12d`

*load the row*

```text
(gdb) x/i $rip
=> 0x7ff609a21476 <Show_Tile.Show_Tile_Push_Registers+20>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x2e               46                   * r8  0x3                3                    * rip    0x7ff609a21479     <Show_Tile.Show_Til…
  rbx 0x5                5                      r9  0x2e               46                     eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x7ff609a23000     140694700306432        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000003
0x5ffe30:    0x0000000000000002    0x0000000000000023
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214b1
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `3`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x3`. `rip` was `0x7ff609a21476` and is now `0x7ff609a21479`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 50, line 77: `mov edx, ebx`

*load the column*

```text
(gdb) x/i $rip
=> 0x7ff609a21479 <Show_Tile.Show_Tile_Push_Registers+23>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x2e               46                     r8  0x3                3                    * rip    0x7ff609a2147b     <Show_Tile.Show_Til…
  rbx 0x5                5                      r9  0x2e               46                     eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x7ff609a23000     140694700306432        cs     0x33               51
* rdx 0x5                5                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63af90           6533008                es     0x2b               43
  rbp 0x7ff609a27048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x63de40           6544960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000003
0x5ffe30:    0x0000000000000002    0x0000000000000023
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff609a27040    0x00007ff609a214b1
(gdb) x/63xb 0x7ff609a23000
0x7ff609a23000 <__data_start__>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23008 <__data_start__+8>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23010 <__data_start__+16>:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x7ff609a23018 <__data_start__+24>:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x7ff609a23020 <__data_start__+32>:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x7ff609a23028 <Text>:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x7ff609a23030 <Text+8>:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x7ff609a23038 <Text+16>:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `5`. Before, `edx` held `3`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x3` and is now `0x5`. `rip` was `0x7ff609a21479` and is now `0x7ff609a2147b`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 41 of the 50 steps of `grid`.** You find all of them in the extra book [34-arrays.pdf](../textbook/steps/34-arrays.pdf).

---

## More Programs

The extra book [34-arrays.pdf](../textbook/steps/34-arrays.pdf) shows the steps of the other programs of this chapter, too: `broken` (11), `count` (42), `fixed` (11), `gaps` (27), `order` (28), `reverse` (92), `walls` (375).

[Back to Week 47](WEEK047.md)
