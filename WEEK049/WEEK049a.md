# Week 49a: Every Line and Every Step in GDB

This is the second notebook of [Week 49](WEEK049.md), *Structs: Offsets, Padding and Data That Knows What to Do*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `offsets.asm`: the source code

```nasm
;
; FILE: offsets.asm
;
; DESCRIPTION:
; Names for the parts of a struct.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Enemy                                                     ; one enemy
.x:
  resd      1                                                   ; column
.y:
  resd      1                                                   ; row
.health:
  resd      1                                                   ; points until it is defeated
.speed:
  resd      1                                                   ; places that it moves in one step
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Robot:
  dd        4, 7, 50, 2                                         ; column, row, health, speed
Text:
  db        "x %d  y %d  health %d", 10, 0                      ; line for the robot
Text_Size:
  db        "size %d", 10, 0                                    ; line for the size

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads three parts of one enemy.
;
; @details rbx is the address of the enemy.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Robot]                                        ; load address of the enemy
  mov       edx, [rbx+Enemy.x]                                  ; load the column
  mov       r8d, [rbx+Enemy.y]                                  ; load the row
  mov       r9d, [rbx+Enemy.health]                             ; load the health
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Text_Size]                                    ; load address of the line
  mov       edx, Enemy_size                                     ; load the size of one enemy
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                          | **What it does**                                             |
| -------- | --------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                     | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                   | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                     | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `struc Enemy`                     | It begins the plan of a thing with several fields, called `Enemy`. It makes no bytes. NASM only counts the distances of the fields. |
| 19       | `.x:`                             | A name for this place inside the data.                       |
| 20       | `resd 1`                          | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 21       | `.y:`                             | A name for this place inside the data.                       |
| 22       | `resd 1`                          | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 23       | `.health:`                        | A name for this place inside the data.                       |
| 24       | `resd 1`                          | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 25       | `.speed:`                         | A name for this place inside the data.                       |
| 26       | `resd 1`                          | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 27       | `endstruc`                        | The plan ends here. NASM now also knows `Enemy_size`, the number of bytes of one whole thing. |
| 33       | `section .data`                   | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `Robot:`                          | A name for the memory that follows. In the code, `Robot` is the address of its first byte, and `[Robot]` is what lies there. |
| 35       | `dd 4, 7, 50, 2`                  | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 36       | `Text:`                           | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 37       | `db "x %d y %d health %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `Text_Size:`                      | A name for the memory that follows. In the code, `Text_Size` is the address of its first byte, and `[Text_Size]` is what lies there. |
| 39       | `db "size %d", 10, 0`             | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 45       | `section .text`                   | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `main:`                           | The function `main` begins here. What it does: Reads three parts of one enemy. |
| 56       | `.main_Push_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `push rbx`                        | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `sub rsp, 32`                     | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 59       | `lea rbx, [Robot]`                | It works out the address of `Robot` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `mov edx, [rbx+Enemy.x]`          | It goes to the memory at the address in `rbx` plus the distance of the field `Enemy.x`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 61       | `mov r8d, [rbx+Enemy.y]`          | It goes to the memory at the address in `rbx` plus the distance of the field `Enemy.y`, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 62       | `mov r9d, [rbx+Enemy.health]`     | It goes to the memory at the address in `rbx` plus the distance of the field `Enemy.health`, reads 4 bytes and copies them into `r9d`. The memory keeps its number. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 63       | `lea rcx, [Text]`                 | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `call printf`                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 65       | `lea rcx, [Text_Size]`            | It works out the address of `Text_Size` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `mov edx, Enemy_size`             | It puts the number `Enemy_size` (the bytes of one whole `Enemy`) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 67       | `call printf`                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 68       | `.main_Pop_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 69       | `xor eax, eax`                    | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `add rsp, 32`                     | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 71       | `pop rbx`                         | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 72       | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `offsets` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK049
PS> nasm -f win64 offsets.asm
PS> gcc offsets.obj -o offsets.exe
PS> gdb -q .\offsets.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7693c1450 in main ()
(gdb) x/i $rip
=> 0x7ff7693c1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 49 offsets
```

#### Step 1 of 15, line 57: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7693c1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7693c7170     140700599218544        r8  0x7971e0           7959008              * rip    0x7ff7693c1451     <main+1>
  rbx 0x7ff7693c7040     140700599218240        r9  0x7936f8           7943928                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd715344355fe     236486071113214        cs     0x33               51
  rdx 0x78def0           7921392                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7693c1490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7693c7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7693c1450` and is now `0x7ff7693c1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 3c 69 f7 7f 00 00`. As a number that is `0x7ff7693c7040`.

#### Step 2 of 15, line 58: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7693c1451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7693c7170     140700599218544        r8  0x7971e0           7959008              * rip    0x7ff7693c1455     <main+5>
  rbx 0x7ff7693c7040     140700599218240        r9  0x7936f8           7943928                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd715344355fe     236486071113214        cs     0x33               51
  rdx 0x78def0           7921392                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7693c7040
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff7693c1451` and is now `0x7ff7693c1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 15, line 59: `lea rbx, [Robot]`

*load address of the enemy*

```text
(gdb) x/i $rip
=> 0x7ff7693c1455 <main+5>:    lea    rbx,[rip+0x1ba4]        # 0x7ff7693c3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7693c7170     140700599218544        r8  0x7971e0           7959008              * rip    0x7ff7693c145c     <main+12>
* rbx 0x7ff7693c3000     140700599201792        r9  0x7936f8           7943928                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd715344355fe     236486071113214        cs     0x33               51
  rdx 0x78def0           7921392                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7693c7040
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7693c3000` goes into `rbx`. This is the address of `Robot`.
- **Registers:**  `rbx` was `0x7ff7693c7040` and is now `0x7ff7693c3000`. `rip` was `0x7ff7693c1455` and is now `0x7ff7693c145c`. The instruction is 7 bytes long (`48 8d 1d a4 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 15, line 60: `mov edx, [rbx+Enemy.x]`

*load the column*

```text
(gdb) x/i $rip
=> 0x7ff7693c145c <main+12>:    mov    edx,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7693c7170     140700599218544        r8  0x7971e0           7959008              * rip    0x7ff7693c145e     <main+14>
  rbx 0x7ff7693c3000     140700599201792        r9  0x7936f8           7943928                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd715344355fe     236486071113214        cs     0x33               51
* rdx 0x4                4                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7693c7040
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7693c3000`. That is the address: `0x7ff7693c3000`. That is the place that we call `Robot`. It copies 4 bytes from the memory at `[rbx+Enemy.x]` into `edx`. The number is `4`. Before, `edx` held `0x78def0`. That old number is gone now. The memory at `[rbx+Enemy.x]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x78def0` and is now `0x4`. `rip` was `0x7ff7693c145c` and is now `0x7ff7693c145e`. The instruction is 2 bytes long (`8b 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7693c3000` (`Robot`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

#### Step 5 of 15, line 61: `mov r8d, [rbx+Enemy.y]`

*load the row*

```text
(gdb) x/i $rip
=> 0x7ff7693c145e <main+14>:    mov    r8d,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff7693c3004
0x7ff7693c3004 <__data_start__+4>:    0x07    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7693c7170     140700599218544      * r8  0x7                7                    * rip    0x7ff7693c1462     <main+18>
  rbx 0x7ff7693c3000     140700599201792        r9  0x7936f8           7943928                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd715344355fe     236486071113214        cs     0x33               51
  rdx 0x4                4                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7693c7040
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7693c3004
0x7ff7693c3004 <__data_start__+4>:    0x07    0x00    0x00    0x00
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7693c3000`. It calculates `rbx+0x4` and gets `0x7ff7693c3004`. That is the place that we call `Robot+4`. It copies 4 bytes from the memory at `[rbx+Enemy.y]` into `r8d`. The number is `7`. Before, `r8d` held `0x7971e0`. That old number is gone now. The memory at `[rbx+Enemy.y]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7971e0` and is now `0x7`. `rip` was `0x7ff7693c145e` and is now `0x7ff7693c1462`. The instruction is 4 bytes long (`44 8b 43 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7693c3004` (`Robot+4`): `07 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `7`.

#### Step 6 of 15, line 62: `mov r9d, [rbx+Enemy.health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff7693c1462 <main+18>:    mov    r9d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff7693c3008
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7693c7170     140700599218544        r8  0x7                7                    * rip    0x7ff7693c1466     <main+22>
  rbx 0x7ff7693c3000     140700599201792      * r9  0x32               50                     eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd715344355fe     236486071113214        cs     0x33               51
  rdx 0x4                4                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7693c7040
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7693c3008
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7693c3000`. It calculates `rbx+0x8` and gets `0x7ff7693c3008`. That is the place that we call `Robot+8`. It copies 4 bytes from the memory at `[rbx+Enemy.health]` into `r9d`. The number is 50 (in hex `0x32`). Before, `r9d` held `0x7936f8`. That old number is gone now. The memory at `[rbx+Enemy.health]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x7936f8` and is now `0x32`. `rip` was `0x7ff7693c1462` and is now `0x7ff7693c1466`. The instruction is 4 bytes long (`44 8b 4b 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7693c3008` (`Robot+8`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 7 of 15, line 63: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7693c1466 <main+22>:    lea    rcx,[rip+0x1ba3]        # 0x7ff7693c3010 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7693c7170     140700599218544        r8  0x7                7                    * rip    0x7ff7693c146d     <main+29>
  rbx 0x7ff7693c3000     140700599201792        r9  0x32               50                     eflags 0x206              [ PF IF ]
* rcx 0x7ff7693c3010     140700599201808        r10 0xd715344355fe     236486071113214        cs     0x33               51
  rdx 0x4                4                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7693c7040
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7693c3010` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7693c3010`. `rip` was `0x7ff7693c1466` and is now `0x7ff7693c146d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 15, line 64: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7693c146d <main+29>:    call   0x7ff7693c25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7693c1472     <main+34>
  rbx 0x7ff7693c3000     140700599201792      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x0000000000000007    0x0000000000000032
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7693c7170` and is now `0x14`. `rcx` was `0x7ff7693c3010` and is now `0x5ffdb0`. `rdx` was `0x4` and is now `0x10000`. `r8` was `0x7` and is now `0x7ffffffffffffffc`. `r9` was `0x32` and is now `0x2042`. `r10` was `0xd715344355fe` and is now `0x5ffa7e`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7693c146d` and is now `0x7ff7693c1472`. The instruction is 5 bytes long (`e8 6e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 15, line 65: `lea rcx, [Text_Size]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7693c1472 <main+34>:    lea    rcx,[rip+0x1bae]        # 0x7ff7693c3027 <Text_Size>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7693c1479     <main+41>
  rbx 0x7ff7693c3000     140700599201792        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7693c3027     140700599201831        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x0000000000000007    0x0000000000000032
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7693c3027` goes into `rcx`. This is the address of `Text_Size`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7693c3027`. `rip` was `0x7ff7693c1472` and is now `0x7ff7693c1479`. The instruction is 7 bytes long (`48 8d 0d ae 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 15, line 66: `mov edx, Enemy_size`

*load the size of one enemy*

```text
(gdb) x/i $rip
=> 0x7ff7693c1479 <main+41>:    mov    edx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7693c147e     <main+46>
  rbx 0x7ff7693c3000     140700599201792        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7693c3027     140700599201831        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10               16                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x0000000000000007    0x0000000000000032
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x10`. `rip` was `0x7ff7693c1479` and is now `0x7ff7693c147e`. The instruction is 5 bytes long (`ba 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 15, line 67: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7693c147e <main+46>:    call   0x7ff7693c25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7693c1483     <main.main_Pop_Regi…
  rbx 0x7ff7693c3000     140700599201792        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000010
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x14` and is now `0x8`. `rcx` was `0x7ff7693c3027` and is now `0x5ffdb0`. `rdx` was `0x10` and is now `0x10000`. `rip` was `0x7ff7693c147e` and is now `0x7ff7693c1483`. The instruction is 5 bytes long (`e8 5d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 15, line 69: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7693c1483 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7693c1485     <main.main_Pop_Regi…
  rbx 0x7ff7693c3000     140700599201792        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000010
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `8`.
- **Registers:**  `rax` was `0x8` and is now `0x0`. `rip` was `0x7ff7693c1483` and is now `0x7ff7693c1485`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 15, line 70: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7693c1485 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7693c1489     <main.main_Pop_Regi…
  rbx 0x7ff7693c3000     140700599201792        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7693c7040    0x00007ff7693c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7693c1490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff7693c1485` and is now `0x7ff7693c1489`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 14 of 15, line 71: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7693c1489 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7693c148a     <main.main_Pop_Regi…
* rbx 0x7ff7693c7040     140700599218240        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7693c10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7693c1490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7693c7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x7ff7693c3000` and is now `0x7ff7693c7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7693c1489` and is now `0x7ff7693c148a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 3c 69 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 15 of 15, line 72: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7693c148a <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7693c10c9     <__tmainCRTStartup+…
  rbx 0x7ff7693c7040     140700599218240        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x78def0           7921392                es     0x2b               43
  rbp 0x7ff7693c7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x78de70           7921264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7693c1490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/48xb 0x7ff7693c3000
0x7ff7693c3000 <__data_start__>:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x7ff7693c3008 <__data_start__+8>:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x7ff7693c3010 <Text>:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x7ff7693c3018 <Text+8>:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x7ff7693c3020 <Text+16>:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x7ff7693c3028 <Text_Size+1>:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7693c10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7693c148a` and is now `0x7ff7693c10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 3c 69 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `enemies.asm`: the source code

```nasm
;
; FILE: enemies.asm
;
; DESCRIPTION:
; Three enemies in one list.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Enemy                                                     ; one enemy
.x:
  resd      1                                                   ; column
.y:
  resd      1                                                   ; row
.health:
  resd      1                                                   ; points until it is defeated
.speed:
  resd      1                                                   ; places that it moves in one step
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Enemies:
  dd        4, 7, 50, 2                                         ; enemy 0: x, y, health, speed
  dd        9, 3, 20, 1                                         ; enemy 1
  dd        1, 5, 80, 3                                         ; enemy 2
Enemies_End:
Text:
  db        "x %d  y %d  health %d", 10, 0                      ; line for one enemy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Subtracts damage from one enemy.
;
; @details It gets an address, so it works for every enemy.
;
; @param   rcx  address of the enemy
; @param   edx  the damage
; @retval  eax  the health that is left
;
Hurt:
.Hurt_Calculate:
  mov       eax, [rcx+Enemy.health]                             ; load the health
  sub       eax, edx                                            ; subtract the damage
  jns       .Hurt_Store                                         ; branch if it is not below 0
  xor       eax, eax                                            ; stop at 0
.Hurt_Store:
  mov       [rcx+Enemy.health], eax                             ; store the new health
  ret                                                           ; return to caller

;
; @brief   Shows all enemies.
;
; @details rbx goes from one enemy to the next. Its size is the step.
;
; @param   None
; @retval  None
;
Show_Enemies:
.Show_Enemies_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Enemies]                                      ; load address of the first enemy
.Show_Enemies_Next:
  mov       edx, [rbx+Enemy.x]                                  ; load the column
  mov       r8d, [rbx+Enemy.y]                                  ; load the row
  mov       r9d, [rbx+Enemy.health]                             ; load the health
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show one enemy
  add       rbx, Enemy_size                                     ; go to the next enemy
  lea       rax, [Enemies_End]                                  ; load address behind the last one
  cmp       rbx, rax                                            ; compare both addresses
  jb        .Show_Enemies_Next                                  ; repeat for all
.Show_Enemies_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Hurts enemy 1 and shows all.
;
; @details The address is the start plus the number times the size.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Enemies+1*Enemy_size]                         ; load address of enemy 1
  mov       edx, 35                                             ; load the damage
  call      Hurt                                                ; hurt it
  call      Show_Enemies                                        ; show all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                          | **What it does**                                             |
| -------- | --------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                     | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                   | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                     | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `struc Enemy`                     | It begins the plan of a thing with several fields, called `Enemy`. It makes no bytes. NASM only counts the distances of the fields. |
| 19       | `.x:`                             | A name for this place inside the data.                       |
| 20       | `resd 1`                          | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 21       | `.y:`                             | A name for this place inside the data.                       |
| 22       | `resd 1`                          | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 23       | `.health:`                        | A name for this place inside the data.                       |
| 24       | `resd 1`                          | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 25       | `.speed:`                         | A name for this place inside the data.                       |
| 26       | `resd 1`                          | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 27       | `endstruc`                        | The plan ends here. NASM now also knows `Enemy_size`, the number of bytes of one whole thing. |
| 33       | `section .data`                   | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `Enemies:`                        | A name for the memory that follows. In the code, `Enemies` is the address of its first byte, and `[Enemies]` is what lies there. |
| 35       | `dd 4, 7, 50, 2`                  | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 36       | `dd 9, 3, 20, 1`                  | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 37       | `dd 1, 5, 80, 3`                  | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 38       | `Enemies_End:`                    | A name for the memory that follows. In the code, `Enemies_End` is the address of its first byte, and `[Enemies_End]` is what lies there. |
| 39       | `Text:`                           | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 40       | `db "x %d y %d health %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 46       | `section .text`                   | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 57       | `Hurt:`                           | The function `Hurt` begins here. What it does: Subtracts damage from one enemy. |
| 58       | `.Hurt_Calculate:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Hurt_Calculate`. |
| 59       | `mov eax, [rcx+Enemy.health]`     | It goes to the memory at the address in `rcx` plus the distance of the field `Enemy.health`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 60       | `sub eax, edx`                    | It subtracts the number in `edx` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 61       | `jns .Hurt_Store`                 | It asks: was the result 0 or more? The flags know it: yes means SF is 0. If yes, the program goes on at `.Hurt_Store`. If no, it simply goes on with the next line. |
| 62       | `xor eax, eax`                    | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 63       | `.Hurt_Store:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Hurt_Store`. |
| 64       | `mov [rcx+Enemy.health], eax`     | It copies the number in `eax` into the memory at the address in `rcx` plus the distance of the field `Enemy.health` (4 bytes). The old number there is gone. No flag changes. |
| 65       | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 75       | `Show_Enemies:`                   | The function `Show_Enemies` begins here. What it does: Shows all enemies. |
| 76       | `.Show_Enemies_Push_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Enemies_Push_Registers`. |
| 77       | `push rbx`                        | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 78       | `sub rsp, 32`                     | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 79       | `lea rbx, [Enemies]`              | It works out the address of `Enemies` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `.Show_Enemies_Next:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Enemies_Next`. |
| 81       | `mov edx, [rbx+Enemy.x]`          | It goes to the memory at the address in `rbx` plus the distance of the field `Enemy.x`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 82       | `mov r8d, [rbx+Enemy.y]`          | It goes to the memory at the address in `rbx` plus the distance of the field `Enemy.y`, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 83       | `mov r9d, [rbx+Enemy.health]`     | It goes to the memory at the address in `rbx` plus the distance of the field `Enemy.health`, reads 4 bytes and copies them into `r9d`. The memory keeps its number. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 84       | `lea rcx, [Text]`                 | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 85       | `call printf`                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 86       | `add rbx, Enemy_size`             | It adds the number `Enemy_size` (the bytes of one whole `Enemy`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 87       | `lea rax, [Enemies_End]`          | It works out the address of `Enemies_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `cmp rbx, rax`                    | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 89       | `jb .Show_Enemies_Next`           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Show_Enemies_Next`. If no, it simply goes on with the next line. |
| 90       | `.Show_Enemies_Pop_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Enemies_Pop_Registers`. |
| 91       | `add rsp, 32`                     | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 92       | `pop rbx`                         | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 93       | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 103      | `main:`                           | The function `main` begins here. What it does: Hurts enemy 1 and shows all. |
| 104      | `.main_Push_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 105      | `sub rsp, 40`                     | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 106      | `lea rcx, [Enemies+1*Enemy_size]` | It works out the address of `Enemies` plus `1*Enemy_size` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 107      | `mov edx, 35`                     | It puts the number 35 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 108      | `call Hurt`                       | It calls the function `Hurt`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Hurt`. When `Hurt` is done, its `ret` comes back to the next line. What `Hurt` does: Subtracts damage from one enemy. |
| 109      | `call Show_Enemies`               | It calls the function `Show_Enemies`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Enemies`. When `Show_Enemies` is done, its `ret` comes back to the next line. What `Show_Enemies` does: Shows all enemies. |
| 110      | `.main_Pop_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 111      | `xor eax, eax`                    | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 112      | `add rsp, 40`                     | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 113      | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `enemies` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK049
PS> nasm -f win64 enemies.asm
PS> gcc enemies.obj -o enemies.exe
PS> gdb -q .\enemies.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff60f9d1495 in main ()
(gdb) x/i $rip
=> 0x7ff60f9d1495 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 49 enemies
```

#### Step 1 of 47, line 105: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1495 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d7170     140694800658800        r8  0x6571e0           6648288              * rip    0x7ff60f9d1499     <main+4>
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x64def0           6610672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60f9d7040
0x5ffe80:    0x0000000000000001    0x00007ff60f9d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff60f9d1495` and is now `0x7ff60f9d1499`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 47, line 106: `lea rcx, [Enemies+1*Enemy_size]`

*load address of enemy 1*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1499 <main+4>:    lea    rcx,[rip+0x1b70]        # 0x7ff60f9d3010 <__data_start__+16>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d7170     140694800658800        r8  0x6571e0           6648288              * rip    0x7ff60f9d14a0     <main+11>
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208                eflags 0x206              [ PF IF ]
* rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x64def0           6610672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60f9d7040
0x5ffe80:    0x0000000000000001    0x00007ff60f9d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60f9d3010` goes into `rcx`. This is the address of `Enemies+16`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff60f9d3010`. `rip` was `0x7ff60f9d1499` and is now `0x7ff60f9d14a0`. The instruction is 7 bytes long (`48 8d 0d 70 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 47, line 107: `mov edx, 35`

*load the damage*

```text
(gdb) x/i $rip
=> 0x7ff60f9d14a0 <main+11>:    mov    edx,0x23
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d7170     140694800658800        r8  0x6571e0           6648288              * rip    0x7ff60f9d14a5     <main+16>
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208                eflags 0x206              [ PF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
* rdx 0x23               35                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60f9d7040
0x5ffe80:    0x0000000000000001    0x00007ff60f9d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It puts the number 35 (in hex `0x23`) into `edx`. That fills 4 bytes. Before, `edx` held `0x64def0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x64def0` and is now `0x23`. `rip` was `0x7ff60f9d14a0` and is now `0x7ff60f9d14a5`. The instruction is 5 bytes long (`ba 23 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 47, line 108: `call Hurt`

*hurt it*

```text
(gdb) x/i $rip
=> 0x7ff60f9d14a5 <main+16>:    call   0x7ff60f9d1450 <Hurt.Hurt_Calculate>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d7170     140694800658800        r8  0x6571e0           6648288              * rip    0x7ff60f9d1450     <Hurt.Hurt_Calculat…
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208                eflags 0x206              [ PF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x23               35                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff60f9d14aa    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff60f9d7040    0x0000000000000001
0x5ffe88:    0x00007ff60f9d10c9    0x00007ff600000002
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff60f9d14aa`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Hurt`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff60f9d14a5` and is now `0x7ff60f9d1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `aa 14 9d 0f f6 7f 00 00`. As a number that is `0x7ff60f9d14aa`.

#### Step 5 of 47, line 59: `mov eax, [rcx+Enemy.health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1450 <Hurt.Hurt_Calculate>:    mov    eax,DWORD PTR [rcx+0x8]
(gdb) x/4xb 0x7ff60f9d3018
0x7ff60f9d3018 <__data_start__+24>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x14               20                     r8  0x6571e0           6648288              * rip    0x7ff60f9d1453     <Hurt.Hurt_Calculat…
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208                eflags 0x206              [ PF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x23               35                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff60f9d14aa    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff60f9d7040    0x0000000000000001
0x5ffe88:    0x00007ff60f9d10c9    0x00007ff600000002
(gdb) x/4xb 0x7ff60f9d3018
0x7ff60f9d3018 <__data_start__+24>:    0x14    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff60f9d3010`. It calculates `rcx+0x8` and gets `0x7ff60f9d3018`. That is the place that we call `Enemies+24`. It copies 4 bytes from the memory at `[rcx+Enemy.health]` into `eax`. The number is 20 (in hex `0x14`). Before, `eax` held `0xf9d7170`. That old number is gone now. The memory at `[rcx+Enemy.health]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff60f9d7170` and is now `0x14`. `rip` was `0x7ff60f9d1450` and is now `0x7ff60f9d1453`. The instruction is 3 bytes long (`8b 41 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60f9d3018` (`Enemies+24`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 6 of 47, line 60: `sub eax, edx`

*subtract the damage*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1453 <Hurt.Hurt_Calculate+3>:    sub    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0xfffffff1         4294967281             r8  0x6571e0           6648288              * rip    0x7ff60f9d1455     <Hurt.Hurt_Calculat…
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208              * eflags 0x283              [ CF SF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x23               35                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff60f9d14aa    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff60f9d7040    0x0000000000000001
0x5ffe88:    0x00007ff60f9d10c9    0x00007ff600000002
```

- **What:** `eax` held 20 (in hex `0x14`). `edx` holds 35 (in hex `0x23`). The processor calculates 20 − 35 = -15 and puts the result into `eax`.
- **Registers:**  `rax` was `0x14` and is now `0xfffffff1`. `rip` was `0x7ff60f9d1453` and is now `0x7ff60f9d1455`. The instruction is 2 bytes long (`29 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 47, line 61: `jns .Hurt_Store`

*branch if it is not below 0*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1455 <Hurt.Hurt_Calculate+5>:    jns    0x7ff60f9d1459 <Hurt.Hurt_Store>
(gdb) stepi
(gdb) info registers
  rax 0xfffffff1         4294967281             r8  0x6571e0           6648288              * rip    0x7ff60f9d1457     <Hurt.Hurt_Calculat…
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208                eflags 0x283              [ CF SF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x23               35                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff60f9d14aa    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff60f9d7040    0x0000000000000001
0x5ffe88:    0x00007ff60f9d10c9    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the result was not below 0? That is so when SF is 0. Right now `SF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff60f9d1455` and is now `0x7ff60f9d1457`. The instruction is 2 bytes long (`79 02`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 47, line 62: `xor eax, eax`

*stop at 0*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1457 <Hurt.Hurt_Calculate+7>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x6571e0           6648288              * rip    0x7ff60f9d1459     <Hurt.Hurt_Store>
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x23               35                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff60f9d14aa    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff60f9d7040    0x0000000000000001
0x5ffe88:    0x00007ff60f9d10c9    0x00007ff600000002
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xfffffff1` (with a sign that is -15).
- **Registers:**  `rax` was `0xfffffff1` and is now `0x0`. `rip` was `0x7ff60f9d1457` and is now `0x7ff60f9d1459`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 47, line 64: `mov [rcx+Enemy.health], eax`

*store the new health*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1459 <Hurt.Hurt_Store>:    mov    DWORD PTR [rcx+0x8],eax
(gdb) x/4xb 0x7ff60f9d3018
0x7ff60f9d3018 <__data_start__+24>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6571e0           6648288              * rip    0x7ff60f9d145c     <Hurt.Hurt_Store+3>
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x23               35                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff60f9d14aa    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff60f9d7040    0x0000000000000001
0x5ffe88:    0x00007ff60f9d10c9    0x00007ff600000002
(gdb) x/4xb 0x7ff60f9d3018
0x7ff60f9d3018 <__data_start__+24>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff60f9d3010`. It calculates `rcx+0x8` and gets `0x7ff60f9d3018`. That is the place that we call `Enemies+24`. It copies 4 bytes from `eax` into the memory at `[rcx+Enemy.health]`. The number is `0`. Before, the memory at `[rcx+Enemy.health]` held 20 (in hex `0x14`). That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff60f9d1459` and is now `0x7ff60f9d145c`. The instruction is 3 bytes long (`89 41 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff60f9d3018` (`Enemies+24`) were `14 00 00 00` and are now `00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 10 of 47, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff60f9d145c <Hurt.Hurt_Store+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6571e0           6648288              * rip    0x7ff60f9d14aa     <main+21>
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x23               35                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60f9d7040
0x5ffe80:    0x0000000000000001    0x00007ff60f9d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff60f9d14aa`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff60f9d145c` and is now `0x7ff60f9d14aa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `aa 14 9d 0f f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 11 of 47, line 109: `call Show_Enemies`

*show all*

```text
(gdb) x/i $rip
=> 0x7ff60f9d14aa <main+21>:    call   0x7ff60f9d145d <Show_Enemies.Show_Enemies_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6571e0           6648288              * rip    0x7ff60f9d145d     <Show_Enemies.Show_…
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x23               35                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff60f9d14af    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff60f9d7040    0x0000000000000001
0x5ffe88:    0x00007ff60f9d10c9    0x00007ff600000002
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff60f9d14af`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Enemies`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff60f9d14aa` and is now `0x7ff60f9d145d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `af 14 9d 0f f6 7f 00 00`. As a number that is `0x7ff60f9d14af`.

#### Step 12 of 47, line 77: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff60f9d145d <Show_Enemies.Show_Enemies_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6571e0           6648288              * rip    0x7ff60f9d145e     <Show_Enemies.Show_…
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x23               35                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60f9d7040
0x5ffe80:    0x0000000000000001    0x00007ff60f9d10c9
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff60f9d7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff60f9d145d` and is now `0x7ff60f9d145e`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 9d 0f f6 7f 00 00`. As a number that is `0x7ff60f9d7040`.

#### Step 13 of 47, line 78: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff60f9d145e <Show_Enemies.Show_Enemies_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6571e0           6648288              * rip    0x7ff60f9d1462     <Show_Enemies.Show_…
  rbx 0x7ff60f9d7040     140694800658496        r9  0x6536f8           6633208              * eflags 0x206              [ PF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x23               35                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff60f9d145e` and is now `0x7ff60f9d1462`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 14 of 47, line 79: `lea rbx, [Enemies]`

*load address of the first enemy*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1462 <Show_Enemies.Show_Enemies_Push_Registers+5>:    lea    rbx,[rip+0x1b97]        # 0x7ff60f9d3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6571e0           6648288              * rip    0x7ff60f9d1469     <Show_Enemies.Show_…
* rbx 0x7ff60f9d3000     140694800642048        r9  0x6536f8           6633208                eflags 0x206              [ PF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x23               35                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60f9d3000` goes into `rbx`. This is the address of `Enemies`.
- **Registers:**  `rbx` was `0x7ff60f9d7040` and is now `0x7ff60f9d3000`. `rip` was `0x7ff60f9d1462` and is now `0x7ff60f9d1469`. The instruction is 7 bytes long (`48 8d 1d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 47, line 81: `mov edx, [rbx+Enemy.x]`

*load the column*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1469 <Show_Enemies.Show_Enemies_Next>:    mov    edx,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff60f9d3000
0x7ff60f9d3000 <__data_start__>:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6571e0           6648288              * rip    0x7ff60f9d146b     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3000     140694800642048        r9  0x6536f8           6633208                eflags 0x206              [ PF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
* rdx 0x4                4                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x7ff60f9d3000
0x7ff60f9d3000 <__data_start__>:    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff60f9d3000`. That is the address: `0x7ff60f9d3000`. That is the place that we call `Enemies`. It copies 4 bytes from the memory at `[rbx+Enemy.x]` into `edx`. The number is `4`. Before, `edx` held 35 (in hex `0x23`). That old number is gone now. The memory at `[rbx+Enemy.x]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x23` and is now `0x4`. `rip` was `0x7ff60f9d1469` and is now `0x7ff60f9d146b`. The instruction is 2 bytes long (`8b 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60f9d3000` (`Enemies`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

#### Step 16 of 47, line 82: `mov r8d, [rbx+Enemy.y]`

*load the row*

```text
(gdb) x/i $rip
=> 0x7ff60f9d146b <Show_Enemies.Show_Enemies_Next+2>:    mov    r8d,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff60f9d3004
0x7ff60f9d3004 <__data_start__+4>:    0x07    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x7                7                    * rip    0x7ff60f9d146f     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3000     140694800642048        r9  0x6536f8           6633208                eflags 0x206              [ PF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x4                4                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x7ff60f9d3004
0x7ff60f9d3004 <__data_start__+4>:    0x07    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff60f9d3000`. It calculates `rbx+0x4` and gets `0x7ff60f9d3004`. That is the place that we call `Enemies+4`. It copies 4 bytes from the memory at `[rbx+Enemy.y]` into `r8d`. The number is `7`. Before, `r8d` held `0x6571e0`. That old number is gone now. The memory at `[rbx+Enemy.y]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x6571e0` and is now `0x7`. `rip` was `0x7ff60f9d146b` and is now `0x7ff60f9d146f`. The instruction is 4 bytes long (`44 8b 43 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60f9d3004` (`Enemies+4`): `07 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `7`.

#### Step 17 of 47, line 83: `mov r9d, [rbx+Enemy.health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff60f9d146f <Show_Enemies.Show_Enemies_Next+6>:    mov    r9d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff60f9d3008
0x7ff60f9d3008 <__data_start__+8>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7                7                    * rip    0x7ff60f9d1473     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3000     140694800642048      * r9  0x32               50                     eflags 0x206              [ PF IF ]
  rcx 0x7ff60f9d3010     140694800642064        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x4                4                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x7ff60f9d3008
0x7ff60f9d3008 <__data_start__+8>:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff60f9d3000`. It calculates `rbx+0x8` and gets `0x7ff60f9d3008`. That is the place that we call `Enemies+8`. It copies 4 bytes from the memory at `[rbx+Enemy.health]` into `r9d`. The number is 50 (in hex `0x32`). Before, `r9d` held `0x6536f8`. That old number is gone now. The memory at `[rbx+Enemy.health]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x6536f8` and is now `0x32`. `rip` was `0x7ff60f9d146f` and is now `0x7ff60f9d1473`. The instruction is 4 bytes long (`44 8b 4b 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60f9d3008` (`Enemies+8`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 18 of 47, line 84: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1473 <Show_Enemies.Show_Enemies_Next+10>:    lea    rcx,[rip+0x1bb6]        # 0x7ff60f9d3030 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7                7                    * rip    0x7ff60f9d147a     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3000     140694800642048        r9  0x32               50                     eflags 0x206              [ PF IF ]
* rcx 0x7ff60f9d3030     140694800642096        r10 0x30409ff8a094     53054119911572         cs     0x33               51
  rdx 0x4                4                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60f9d3030` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ff60f9d3010` and is now `0x7ff60f9d3030`. `rip` was `0x7ff60f9d1473` and is now `0x7ff60f9d147a`. The instruction is 7 bytes long (`48 8d 0d b6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 47, line 85: `call printf`

*show one enemy*

```text
(gdb) x/i $rip
=> 0x7ff60f9d147a <Show_Enemies.Show_Enemies_Next+17>:    call   0x7ff60f9d2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d147f     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3000     140694800642048      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816              * r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000004
0x5ffe40:    0x0000000000000007    0x0000000000000032
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rcx` was `0x7ff60f9d3030` and is now `0x5ffd80`. `rdx` was `0x4` and is now `0x10000`. `r8` was `0x7` and is now `0x7ffffffffffffffc`. `r9` was `0x32` and is now `0x2042`. `r10` was `0x30409ff8a094` and is now `0x5ffa4e`. `r11` was `0x5ffe88` and is now `0x5ffc80`. `rip` was `0x7ff60f9d147a` and is now `0x7ff60f9d147f`. The instruction is 5 bytes long (`e8 81 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 47, line 86: `add rbx, Enemy_size`

*go to the next enemy*

```text
(gdb) x/i $rip
=> 0x7ff60f9d147f <Show_Enemies.Show_Enemies_Next+22>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d1483     <Show_Enemies.Show_…
* rbx 0x7ff60f9d3010     140694800642064        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000004
0x5ffe40:    0x0000000000000007    0x0000000000000032
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `rbx` held `0x7ff60f9d3000`. The processor calculates 0x7ff60f9d3000 + 16 = 0x7ff60f9d3010 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff60f9d3000` and is now `0x7ff60f9d3010`. `rip` was `0x7ff60f9d147f` and is now `0x7ff60f9d1483`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 47, line 87: `lea rax, [Enemies_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1483 <Show_Enemies.Show_Enemies_Next+26>:    lea    rax,[rip+0x1ba6]        # 0x7ff60f9d3030 <Text>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d148a     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3010     140694800642064        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000004
0x5ffe40:    0x0000000000000007    0x0000000000000032
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60f9d3030` goes into `rax`. This is the address of `Text`.
- **Registers:**  `rax` was `0x14` and is now `0x7ff60f9d3030`. `rip` was `0x7ff60f9d1483` and is now `0x7ff60f9d148a`. The instruction is 7 bytes long (`48 8d 05 a6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 47, line 88: `cmp rbx, rax`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x7ff60f9d148a <Show_Enemies.Show_Enemies_Next+33>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d148d     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3010     140694800642064        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000004
0x5ffe40:    0x0000000000000007    0x0000000000000032
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff60f9d3010`, with `rax`, which holds `0x7ff60f9d3030`. Secretly it subtracts: 0x7ff60f9d3010 − 0x7ff60f9d3030 = -32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60f9d148a` and is now `0x7ff60f9d148d`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 47, line 89: `jb .Show_Enemies_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60f9d148d <Show_Enemies.Show_Enemies_Next+36>:    jb     0x7ff60f9d1469 <Show_Enemies.Show_Enemies_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d1469     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3010     140694800642064        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000004
0x5ffe40:    0x0000000000000007    0x0000000000000032
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Enemies_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60f9d148d` and is now `0x7ff60f9d1469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 47, line 81: `mov edx, [rbx+Enemy.x]`

*load the column*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1469 <Show_Enemies.Show_Enemies_Next>:    mov    edx,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff60f9d3010
0x7ff60f9d3010 <__data_start__+16>:    0x09    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d146b     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3010     140694800642064        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x9                9                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000004
0x5ffe40:    0x0000000000000007    0x0000000000000032
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x7ff60f9d3010
0x7ff60f9d3010 <__data_start__+16>:    0x09    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff60f9d3010`. That is the address: `0x7ff60f9d3010`. That is the place that we call `Enemies+16`. It copies 4 bytes from the memory at `[rbx+Enemy.x]` into `edx`. The number is `9`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Enemy.x]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x9`. `rip` was `0x7ff60f9d1469` and is now `0x7ff60f9d146b`. The instruction is 2 bytes long (`8b 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60f9d3010` (`Enemies+16`): `09 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `9`.

#### Step 25 of 47, line 82: `mov r8d, [rbx+Enemy.y]`

*load the row*

```text
(gdb) x/i $rip
=> 0x7ff60f9d146b <Show_Enemies.Show_Enemies_Next+2>:    mov    r8d,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff60f9d3014
0x7ff60f9d3014 <__data_start__+20>:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096      * r8  0x3                3                    * rip    0x7ff60f9d146f     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3010     140694800642064        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x9                9                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000004
0x5ffe40:    0x0000000000000007    0x0000000000000032
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x7ff60f9d3014
0x7ff60f9d3014 <__data_start__+20>:    0x03    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff60f9d3010`. It calculates `rbx+0x4` and gets `0x7ff60f9d3014`. That is the place that we call `Enemies+20`. It copies 4 bytes from the memory at `[rbx+Enemy.y]` into `r8d`. The number is `3`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[rbx+Enemy.y]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x3`. `rip` was `0x7ff60f9d146b` and is now `0x7ff60f9d146f`. The instruction is 4 bytes long (`44 8b 43 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60f9d3014` (`Enemies+20`): `03 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `3`.

#### Step 26 of 47, line 83: `mov r9d, [rbx+Enemy.health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff60f9d146f <Show_Enemies.Show_Enemies_Next+6>:    mov    r9d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff60f9d3018
0x7ff60f9d3018 <__data_start__+24>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x3                3                    * rip    0x7ff60f9d1473     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3010     140694800642064      * r9  0x0                0                      eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x9                9                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000004
0x5ffe40:    0x0000000000000007    0x0000000000000032
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x7ff60f9d3018
0x7ff60f9d3018 <__data_start__+24>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff60f9d3010`. It calculates `rbx+0x8` and gets `0x7ff60f9d3018`. That is the place that we call `Enemies+24`. It copies 4 bytes from the memory at `[rbx+Enemy.health]` into `r9d`. The number is `0`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[rbx+Enemy.health]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x0`. `rip` was `0x7ff60f9d146f` and is now `0x7ff60f9d1473`. The instruction is 4 bytes long (`44 8b 4b 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60f9d3018` (`Enemies+24`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 27 of 47, line 84: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1473 <Show_Enemies.Show_Enemies_Next+10>:    lea    rcx,[rip+0x1bb6]        # 0x7ff60f9d3030 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x3                3                    * rip    0x7ff60f9d147a     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3010     140694800642064        r9  0x0                0                      eflags 0x283              [ CF SF IF ]
* rcx 0x7ff60f9d3030     140694800642096        r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x9                9                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000004
0x5ffe40:    0x0000000000000007    0x0000000000000032
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60f9d3030` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffd80` and is now `0x7ff60f9d3030`. `rip` was `0x7ff60f9d1473` and is now `0x7ff60f9d147a`. The instruction is 7 bytes long (`48 8d 0d b6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 47, line 85: `call printf`

*show one enemy*

```text
(gdb) x/i $rip
=> 0x7ff60f9d147a <Show_Enemies.Show_Enemies_Next+17>:    call   0x7ff60f9d2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d147f     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3010     140694800642064      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816              * r10 0x5ffa4f           6289999                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000009
0x5ffe40:    0x0000000000000003    0x0000000000000000
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60f9d3030` and is now `0x13`. `rcx` was `0x7ff60f9d3030` and is now `0x5ffd80`. `rdx` was `0x9` and is now `0x10000`. `r8` was `0x3` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x5ffa4e` and is now `0x5ffa4f`. `rip` was `0x7ff60f9d147a` and is now `0x7ff60f9d147f`. The instruction is 5 bytes long (`e8 81 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 47, line 86: `add rbx, Enemy_size`

*go to the next enemy*

```text
(gdb) x/i $rip
=> 0x7ff60f9d147f <Show_Enemies.Show_Enemies_Next+22>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d1483     <Show_Enemies.Show_…
* rbx 0x7ff60f9d3020     140694800642080        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000009
0x5ffe40:    0x0000000000000003    0x0000000000000000
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `rbx` held `0x7ff60f9d3010`. The processor calculates 0x7ff60f9d3010 + 16 = 0x7ff60f9d3020 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff60f9d3010` and is now `0x7ff60f9d3020`. `rip` was `0x7ff60f9d147f` and is now `0x7ff60f9d1483`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 47, line 87: `lea rax, [Enemies_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1483 <Show_Enemies.Show_Enemies_Next+26>:    lea    rax,[rip+0x1ba6]        # 0x7ff60f9d3030 <Text>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d148a     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3020     140694800642080        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000009
0x5ffe40:    0x0000000000000003    0x0000000000000000
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60f9d3030` goes into `rax`. This is the address of `Text`.
- **Registers:**  `rax` was `0x13` and is now `0x7ff60f9d3030`. `rip` was `0x7ff60f9d1483` and is now `0x7ff60f9d148a`. The instruction is 7 bytes long (`48 8d 05 a6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 47, line 88: `cmp rbx, rax`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x7ff60f9d148a <Show_Enemies.Show_Enemies_Next+33>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d148d     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3020     140694800642080        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000009
0x5ffe40:    0x0000000000000003    0x0000000000000000
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff60f9d3020`, with `rax`, which holds `0x7ff60f9d3030`. Secretly it subtracts: 0x7ff60f9d3020 − 0x7ff60f9d3030 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60f9d148a` and is now `0x7ff60f9d148d`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 47, line 89: `jb .Show_Enemies_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60f9d148d <Show_Enemies.Show_Enemies_Next+36>:    jb     0x7ff60f9d1469 <Show_Enemies.Show_Enemies_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d1469     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3020     140694800642080        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000009
0x5ffe40:    0x0000000000000003    0x0000000000000000
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Enemies_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60f9d148d` and is now `0x7ff60f9d1469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 47, line 81: `mov edx, [rbx+Enemy.x]`

*load the column*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1469 <Show_Enemies.Show_Enemies_Next>:    mov    edx,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff60f9d3020
0x7ff60f9d3020 <__data_start__+32>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d146b     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3020     140694800642080        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4f           6289999                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000009
0x5ffe40:    0x0000000000000003    0x0000000000000000
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x7ff60f9d3020
0x7ff60f9d3020 <__data_start__+32>:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff60f9d3020`. That is the address: `0x7ff60f9d3020`. That is the place that we call `Enemies+32`. It copies 4 bytes from the memory at `[rbx+Enemy.x]` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Enemy.x]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff60f9d1469` and is now `0x7ff60f9d146b`. The instruction is 2 bytes long (`8b 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60f9d3020` (`Enemies+32`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 34 of 47, line 82: `mov r8d, [rbx+Enemy.y]`

*load the row*

```text
(gdb) x/i $rip
=> 0x7ff60f9d146b <Show_Enemies.Show_Enemies_Next+2>:    mov    r8d,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff60f9d3024
0x7ff60f9d3024 <__data_start__+36>:    0x05    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096      * r8  0x5                5                    * rip    0x7ff60f9d146f     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3020     140694800642080        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000009
0x5ffe40:    0x0000000000000003    0x0000000000000000
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x7ff60f9d3024
0x7ff60f9d3024 <__data_start__+36>:    0x05    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff60f9d3020`. It calculates `rbx+0x4` and gets `0x7ff60f9d3024`. That is the place that we call `Enemies+36`. It copies 4 bytes from the memory at `[rbx+Enemy.y]` into `r8d`. The number is `5`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[rbx+Enemy.y]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x5`. `rip` was `0x7ff60f9d146b` and is now `0x7ff60f9d146f`. The instruction is 4 bytes long (`44 8b 43 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60f9d3024` (`Enemies+36`): `05 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `5`.

#### Step 35 of 47, line 83: `mov r9d, [rbx+Enemy.health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff60f9d146f <Show_Enemies.Show_Enemies_Next+6>:    mov    r9d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff60f9d3028
0x7ff60f9d3028 <__data_start__+40>:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x5                5                    * rip    0x7ff60f9d1473     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3020     140694800642080      * r9  0x50               80                     eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000009
0x5ffe40:    0x0000000000000003    0x0000000000000000
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x7ff60f9d3028
0x7ff60f9d3028 <__data_start__+40>:    0x50    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff60f9d3020`. It calculates `rbx+0x8` and gets `0x7ff60f9d3028`. That is the place that we call `Enemies+40`. It copies 4 bytes from the memory at `[rbx+Enemy.health]` into `r9d`. The number is 80 (in hex `0x50`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[rbx+Enemy.health]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x50`. `rip` was `0x7ff60f9d146f` and is now `0x7ff60f9d1473`. The instruction is 4 bytes long (`44 8b 4b 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60f9d3028` (`Enemies+40`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 36 of 47, line 84: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1473 <Show_Enemies.Show_Enemies_Next+10>:    lea    rcx,[rip+0x1bb6]        # 0x7ff60f9d3030 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x5                5                    * rip    0x7ff60f9d147a     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3020     140694800642080        r9  0x50               80                     eflags 0x287              [ CF PF SF IF ]
* rcx 0x7ff60f9d3030     140694800642096        r10 0x5ffa4f           6289999                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000009
0x5ffe40:    0x0000000000000003    0x0000000000000000
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60f9d3030` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffd80` and is now `0x7ff60f9d3030`. `rip` was `0x7ff60f9d1473` and is now `0x7ff60f9d147a`. The instruction is 7 bytes long (`48 8d 0d b6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 47, line 85: `call printf`

*show one enemy*

```text
(gdb) x/i $rip
=> 0x7ff60f9d147a <Show_Enemies.Show_Enemies_Next+17>:    call   0x7ff60f9d2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d147f     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3020     140694800642080      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816              * r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000001
0x5ffe40:    0x0000000000000005    0x0000000000000050
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60f9d3030` and is now `0x14`. `rcx` was `0x7ff60f9d3030` and is now `0x5ffd80`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x5` and is now `0x7ffffffffffffffc`. `r9` was `0x50` and is now `0x2042`. `r10` was `0x5ffa4f` and is now `0x5ffa4e`. `rip` was `0x7ff60f9d147a` and is now `0x7ff60f9d147f`. The instruction is 5 bytes long (`e8 81 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 47, line 86: `add rbx, Enemy_size`

*go to the next enemy*

```text
(gdb) x/i $rip
=> 0x7ff60f9d147f <Show_Enemies.Show_Enemies_Next+22>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d1483     <Show_Enemies.Show_…
* rbx 0x7ff60f9d3030     140694800642096        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000001
0x5ffe40:    0x0000000000000005    0x0000000000000050
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `rbx` held `0x7ff60f9d3020`. The processor calculates 0x7ff60f9d3020 + 16 = 0x7ff60f9d3030 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff60f9d3020` and is now `0x7ff60f9d3030`. `rip` was `0x7ff60f9d147f` and is now `0x7ff60f9d1483`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 47, line 87: `lea rax, [Enemies_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1483 <Show_Enemies.Show_Enemies_Next+26>:    lea    rax,[rip+0x1ba6]        # 0x7ff60f9d3030 <Text>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d148a     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3030     140694800642096        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000001
0x5ffe40:    0x0000000000000005    0x0000000000000050
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60f9d3030` goes into `rax`. This is the address of `Text`.
- **Registers:**  `rax` was `0x14` and is now `0x7ff60f9d3030`. `rip` was `0x7ff60f9d1483` and is now `0x7ff60f9d148a`. The instruction is 7 bytes long (`48 8d 05 a6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 47, line 88: `cmp rbx, rax`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x7ff60f9d148a <Show_Enemies.Show_Enemies_Next+33>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d148d     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3030     140694800642096        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000001
0x5ffe40:    0x0000000000000005    0x0000000000000050
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff60f9d3030`, with `rax`, which holds `0x7ff60f9d3030`. Secretly it subtracts: 0x7ff60f9d3030 − 0x7ff60f9d3030 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60f9d148a` and is now `0x7ff60f9d148d`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 47, line 89: `jb .Show_Enemies_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60f9d148d <Show_Enemies.Show_Enemies_Next+36>:    jb     0x7ff60f9d1469 <Show_Enemies.Show_Enemies_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d148f     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3030     140694800642096        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x0000000000000001
0x5ffe40:    0x0000000000000005    0x0000000000000050
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff60f9d148d` and is now `0x7ff60f9d148f`. The instruction is 2 bytes long (`72 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 47, line 91: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff60f9d148f <Show_Enemies.Show_Enemies_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d1493     <Show_Enemies.Show_…
  rbx 0x7ff60f9d3030     140694800642096        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60f9d7040    0x00007ff60f9d14af
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60f9d7040
0x5ffe80:    0x0000000000000001    0x00007ff60f9d10c9
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 32 = 6291024 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe50`. `rip` was `0x7ff60f9d148f` and is now `0x7ff60f9d1493`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 43 of 47, line 92: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1493 <Show_Enemies.Show_Enemies_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d1494     <Show_Enemies.Show_…
* rbx 0x7ff60f9d7040     140694800658496        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff60f9d14af    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff60f9d7040    0x0000000000000001
0x5ffe88:    0x00007ff60f9d10c9    0x00007ff600000002
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff60f9d7040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x7ff60f9d3030` and is now `0x7ff60f9d7040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff60f9d1493` and is now `0x7ff60f9d1494`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 9d 0f f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 47, line 93: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff60f9d1494 <Show_Enemies.Show_Enemies_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff60f9d3030     140694800642096        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d14af     <main.main_Pop_Regi…
  rbx 0x7ff60f9d7040     140694800658496        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60f9d7040
0x5ffe80:    0x0000000000000001    0x00007ff60f9d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff60f9d14af`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff60f9d1494` and is now `0x7ff60f9d14af`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `af 14 9d 0f f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 47, line 111: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff60f9d14af <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d14b1     <main.main_Pop_Regi…
  rbx 0x7ff60f9d7040     140694800658496        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60f9d7040
0x5ffe80:    0x0000000000000001    0x00007ff60f9d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 261959728 (in hex `0xf9d3030`).
- **Registers:**  `rax` was `0x7ff60f9d3030` and is now `0x0`. `rip` was `0x7ff60f9d14af` and is now `0x7ff60f9d14b1`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 47, line 112: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff60f9d14b1 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d14b5     <main.main_Pop_Regi…
  rbx 0x7ff60f9d7040     140694800658496        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff60f9d10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff60f9d14c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff60f9d14b1` and is now `0x7ff60f9d14b5`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 47 of 47, line 113: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff60f9d14b5 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60f9d10c9     <__tmainCRTStartup+…
  rbx 0x7ff60f9d7040     140694800658496        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x64def0           6610672                es     0x2b               43
  rbp 0x7ff60f9d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x64de70           6610544                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff60f9d14c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff60f9d10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff60f9d14b5` and is now `0x7ff60f9d10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 9d 0f f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `padding.asm`: the source code

```nasm
;
; FILE: padding.asm
;
; DESCRIPTION:
; The same parts in two orders.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Loose                                                     ; parts in a bad order
.kind:
  resb      1                                                   ; a small number
  alignb    8                                                   ; 7 empty bytes
.name:
  resq      1                                                   ; address of its name
.open:
  resb      1                                                   ; 1 or 0
  alignb    8                                                   ; 7 empty bytes
endstruc

struc Tight                                                     ; the same parts in a good order
.name:
  resq      1                                                   ; address of its name
.kind:
  resb      1                                                   ; a small number
.open:
  resb      1                                                   ; 1 or 0
  alignb    8                                                   ; 6 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "loose %d, tight %d", 10, 0                         ; line for both sizes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the size of two structs.
;
; @details Only the order of the parts is different.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       edx, Loose_size                                     ; load the first size
  mov       r8d, Tight_size                                     ; load the second size
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                         | **What it does**                                             |
| -------- | -------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                    | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                  | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                    | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `struc Loose`                    | It begins the plan of a thing with several fields, called `Loose`. It makes no bytes. NASM only counts the distances of the fields. |
| 19       | `.kind:`                         | A name for this place inside the data.                       |
| 20       | `resb 1`                         | It reserves room in memory: 1 byte. It is 0 when the program starts. |
| 21       | `alignb 8`                       | It leaves bytes empty until the address is divisible by 8.   |
| 22       | `.name:`                         | A name for this place inside the data.                       |
| 23       | `resq 1`                         | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 24       | `.open:`                         | A name for this place inside the data.                       |
| 25       | `resb 1`                         | It reserves room in memory: 1 byte. It is 0 when the program starts. |
| 26       | `alignb 8`                       | It leaves bytes empty until the address is divisible by 8.   |
| 27       | `endstruc`                       | The plan ends here. NASM now also knows `Loose_size`, the number of bytes of one whole thing. |
| 29       | `struc Tight`                    | It begins the plan of a thing with several fields, called `Tight`. It makes no bytes. NASM only counts the distances of the fields. |
| 30       | `.name:`                         | A name for this place inside the data.                       |
| 31       | `resq 1`                         | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 32       | `.kind:`                         | A name for this place inside the data.                       |
| 33       | `resb 1`                         | It reserves room in memory: 1 byte. It is 0 when the program starts. |
| 34       | `.open:`                         | A name for this place inside the data.                       |
| 35       | `resb 1`                         | It reserves room in memory: 1 byte. It is 0 when the program starts. |
| 36       | `alignb 8`                       | It leaves bytes empty until the address is divisible by 8.   |
| 37       | `endstruc`                       | The plan ends here. NASM now also knows `Tight_size`, the number of bytes of one whole thing. |
| 43       | `section .data`                  | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 44       | `Text:`                          | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 45       | `db "loose %d, tight %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 51       | `section .text`                  | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 61       | `main:`                          | The function `main` begins here. What it does: Shows the size of two structs. |
| 62       | `.main_Push_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 63       | `sub rsp, 40`                    | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `mov edx, Loose_size`            | It puts the number `Loose_size` (the bytes of one whole `Loose`) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 65       | `mov r8d, Tight_size`            | It puts the number `Tight_size` (the bytes of one whole `Tight`) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 66       | `lea rcx, [Text]`                | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `call printf`                    | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 68       | `.main_Pop_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 69       | `xor eax, eax`                   | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `add rsp, 40`                    | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 71       | `ret`                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `padding` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK049
PS> nasm -f win64 padding.asm
PS> gcc padding.obj -o padding.exe
PS> gdb -q .\padding.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7d2381450 in main ()
(gdb) x/i $rip
=> 0x7ff7d2381450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 49 padding
```

#### Step 1 of 8, line 63: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d2381450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2387170     140702360564080        r8  0x7371e0           7565792              * rip    0x7ff7d2381454     <main+4>
  rbx 0x7ff7d2387040     140702360563776        r9  0x7336f8           7550712                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xdea8730852ae     244815065797294        cs     0x33               51
  rdx 0x72def0           7528176                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d2387048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d2387040
0x5ffe80:    0x0000000000000001    0x00007ff7d23810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/20xb 0x7ff7d2383000
0x7ff7d2383000 <__data_start__>:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x7ff7d2383008 <__data_start__+8>:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x7ff7d2383010 <__data_start__+16>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff7d2381450` and is now `0x7ff7d2381454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 8, line 64: `mov edx, Loose_size`

*load the first size*

```text
(gdb) x/i $rip
=> 0x7ff7d2381454 <main+4>:    mov    edx,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2387170     140702360564080        r8  0x7371e0           7565792              * rip    0x7ff7d2381459     <main+9>
  rbx 0x7ff7d2387040     140702360563776        r9  0x7336f8           7550712                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xdea8730852ae     244815065797294        cs     0x33               51
* rdx 0x18               24                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d2387048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d2387040
0x5ffe80:    0x0000000000000001    0x00007ff7d23810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/20xb 0x7ff7d2383000
0x7ff7d2383000 <__data_start__>:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x7ff7d2383008 <__data_start__+8>:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x7ff7d2383010 <__data_start__+16>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 24 (in hex `0x18`) into `edx`. That fills 4 bytes. Before, `edx` held `0x72def0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x72def0` and is now `0x18`. `rip` was `0x7ff7d2381454` and is now `0x7ff7d2381459`. The instruction is 5 bytes long (`ba 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 8, line 65: `mov r8d, Tight_size`

*load the second size*

```text
(gdb) x/i $rip
=> 0x7ff7d2381459 <main+9>:    mov    r8d,0x10
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2387170     140702360564080      * r8  0x10               16                   * rip    0x7ff7d238145f     <main+15>
  rbx 0x7ff7d2387040     140702360563776        r9  0x7336f8           7550712                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xdea8730852ae     244815065797294        cs     0x33               51
  rdx 0x18               24                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d2387048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d2387040
0x5ffe80:    0x0000000000000001    0x00007ff7d23810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/20xb 0x7ff7d2383000
0x7ff7d2383000 <__data_start__>:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x7ff7d2383008 <__data_start__+8>:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x7ff7d2383010 <__data_start__+16>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x7371e0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7371e0` and is now `0x10`. `rip` was `0x7ff7d2381459` and is now `0x7ff7d238145f`. The instruction is 6 bytes long (`41 b8 10 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 8, line 66: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d238145f <main+15>:    lea    rcx,[rip+0x1b9a]        # 0x7ff7d2383000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2387170     140702360564080        r8  0x10               16                   * rip    0x7ff7d2381466     <main+22>
  rbx 0x7ff7d2387040     140702360563776        r9  0x7336f8           7550712                eflags 0x206              [ PF IF ]
* rcx 0x7ff7d2383000     140702360547328        r10 0xdea8730852ae     244815065797294        cs     0x33               51
  rdx 0x18               24                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d2387048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d2387040
0x5ffe80:    0x0000000000000001    0x00007ff7d23810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/20xb 0x7ff7d2383000
0x7ff7d2383000 <__data_start__>:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x7ff7d2383008 <__data_start__+8>:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x7ff7d2383010 <__data_start__+16>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2383000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7d2383000`. `rip` was `0x7ff7d238145f` and is now `0x7ff7d2381466`. The instruction is 7 bytes long (`48 8d 0d 9a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 8, line 67: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d2381466 <main+22>:    call   0x7ff7d23825c0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d238146b     <main.main_Pop_Regi…
  rbx 0x7ff7d2387040     140702360563776      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d2387048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000018
0x5ffe70:    0x0000000000000010    0x00000000007336f8
0x5ffe80:    0x0000000000000001    0x00007ff7d23810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/20xb 0x7ff7d2383000
0x7ff7d2383000 <__data_start__>:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x7ff7d2383008 <__data_start__+8>:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x7ff7d2383010 <__data_start__+16>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7d2387170` and is now `0x13`. `rcx` was `0x7ff7d2383000` and is now `0x5ffdb0`. `rdx` was `0x18` and is now `0x10000`. `r8` was `0x10` and is now `0x7ffffffffffffffc`. `r9` was `0x7336f8` and is now `0x2042`. `r10` was `0xdea8730852ae` and is now `0x5ffa7e`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7d2381466` and is now `0x7ff7d238146b`. The instruction is 5 bytes long (`e8 55 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 8, line 69: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7d238146b <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d238146d     <main.main_Pop_Regi…
  rbx 0x7ff7d2387040     140702360563776        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d2387048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000018
0x5ffe70:    0x0000000000000010    0x00000000007336f8
0x5ffe80:    0x0000000000000001    0x00007ff7d23810c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/20xb 0x7ff7d2383000
0x7ff7d2383000 <__data_start__>:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x7ff7d2383008 <__data_start__+8>:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x7ff7d2383010 <__data_start__+16>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 19 (in hex `0x13`).
- **Registers:**  `rax` was `0x13` and is now `0x0`. `rip` was `0x7ff7d238146b` and is now `0x7ff7d238146d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 8, line 70: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d238146d <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2381471     <main.main_Pop_Regi…
  rbx 0x7ff7d2387040     140702360563776        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d2387048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7d23810c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d2381480    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/20xb 0x7ff7d2383000
0x7ff7d2383000 <__data_start__>:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x7ff7d2383008 <__data_start__+8>:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x7ff7d2383010 <__data_start__+16>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff7d238146d` and is now `0x7ff7d2381471`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 8, line 71: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7d2381471 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d23810c9     <__tmainCRTStartup+…
  rbx 0x7ff7d2387040     140702360563776        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x72def0           7528176                es     0x2b               43
  rbp 0x7ff7d2387048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x72de70           7528048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d2381480
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/20xb 0x7ff7d2383000
0x7ff7d2383000 <__data_start__>:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x7ff7d2383008 <__data_start__+8>:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x7ff7d2383010 <__data_start__+16>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d23810c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7d2381471` and is now `0x7ff7d23810c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 38 d2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `think.asm`: the source code

```nasm
;
; FILE: think.asm
;
; DESCRIPTION:
; Every thing has a function of its own.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Thing                                                     ; something that lives
.think:
  resq      1                                                   ; address of its function
.x:
  resd      1                                                   ; column
.speed:
  resd      1                                                   ; places that it moves
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Things:
  dq        Walk                                                ; thing 0 walks
  dd        10, 3                                               ; column and speed
  dq        Sleep_On                                            ; thing 1 sleeps
  dd        20, 5                                               ; column and speed
  dq        Walk                                                ; thing 2 walks back
  dd        30, -4                                              ; column and speed
Things_End:
Text:
  db        "x %d", 10, 0                                       ; line for one thing

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a thing by its speed.
;
; @details A speed below zero goes to the left.
;
; @param   rcx  address of the thing
; @retval  None
;
Walk:
.Walk_Move:
  mov       eax, [rcx+Thing.speed]                              ; load the speed
  add       [rcx+Thing.x], eax                                  ; move it
  ret                                                           ; return to caller

;
; @brief   Does nothing at all.
;
; @details A thing that sleeps needs a function, too.
;
; @param   rcx  address of the thing
; @retval  None
;
Sleep_On:
.Sleep_On_Done:
  ret                                                           ; return to caller

;
; @brief   Lets all things think once.
;
; @details It does not know what they do.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Things]                                       ; load address of the first thing
.main_Next:
  mov       rcx, rbx                                            ; load address of the thing
  call      [rbx+Thing.think]                                   ; let it think
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [rbx+Thing.x]                                  ; load its column
  call      printf                                              ; show it
  add       rbx, Thing_size                                     ; go to the next thing
  lea       rax, [Things_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both addresses
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                     | **What it does**                                             |
| -------- | ---------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`              | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `struc Thing`                | It begins the plan of a thing with several fields, called `Thing`. It makes no bytes. NASM only counts the distances of the fields. |
| 19       | `.think:`                    | A name for this place inside the data.                       |
| 20       | `resq 1`                     | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 21       | `.x:`                        | A name for this place inside the data.                       |
| 22       | `resd 1`                     | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 23       | `.speed:`                    | A name for this place inside the data.                       |
| 24       | `resd 1`                     | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 25       | `endstruc`                   | The plan ends here. NASM now also knows `Thing_size`, the number of bytes of one whole thing. |
| 31       | `section .data`              | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 32       | `Things:`                    | A name for the memory that follows. In the code, `Things` is the address of its first byte, and `[Things]` is what lies there. |
| 33       | `dq Walk`                    | It writes a number into memory. `dq` means 8 bytes for each number. |
| 34       | `dd 10, 3`                   | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 35       | `dq Sleep_On`                | It writes a number into memory. `dq` means 8 bytes for each number. |
| 36       | `dd 20, 5`                   | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 37       | `dq Walk`                    | It writes a number into memory. `dq` means 8 bytes for each number. |
| 38       | `dd 30, -4`                  | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 39       | `Things_End:`                | A name for the memory that follows. In the code, `Things_End` is the address of its first byte, and `[Things_End]` is what lies there. |
| 40       | `Text:`                      | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 41       | `db "x %d", 10, 0`           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 47       | `section .text`              | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 57       | `Walk:`                      | The function `Walk` begins here. What it does: Moves a thing by its speed. |
| 58       | `.Walk_Move:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Walk_Move`. |
| 59       | `mov eax, [rcx+Thing.speed]` | It goes to the memory at the address in `rcx` plus the distance of the field `Thing.speed`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 60       | `add [rcx+Thing.x], eax`     | It adds the number in `eax` to the memory at the address in `rcx` plus the distance of the field `Thing.x` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 61       | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 71       | `Sleep_On:`                  | The function `Sleep_On` begins here. What it does: Does nothing at all. |
| 72       | `.Sleep_On_Done:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Sleep_On_Done`. |
| 73       | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 83       | `main:`                      | The function `main` begins here. What it does: Lets all things think once. |
| 84       | `.main_Push_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 85       | `push rbx`                   | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 86       | `sub rsp, 32`                | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 87       | `lea rbx, [Things]`          | It works out the address of `Things` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `.main_Next:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 89       | `mov rcx, rbx`               | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 90       | `call [rbx+Thing.think]`     | It calls the function whose address stands in memory at the address in `rbx` plus the distance of the field `Thing.think`. |
| 91       | `lea rcx, [Text]`            | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 92       | `mov edx, [rbx+Thing.x]`     | It goes to the memory at the address in `rbx` plus the distance of the field `Thing.x`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 93       | `call printf`                | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 94       | `add rbx, Thing_size`        | It adds the number `Thing_size` (the bytes of one whole `Thing`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 95       | `lea rax, [Things_End]`      | It works out the address of `Things_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 96       | `cmp rbx, rax`               | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 97       | `jb .main_Next`              | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 98       | `.main_Pop_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 99       | `xor eax, eax`               | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 100      | `add rsp, 32`                | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 101      | `pop rbx`                    | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 102      | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `think` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK049
PS> nasm -f win64 think.asm
PS> gcc think.obj -o think.exe
PS> gdb -q .\think.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7f0de1458 in main ()
(gdb) x/i $rip
=> 0x7ff7f0de1458 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 49 think
```

#### Step 1 of 41, line 85: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1458 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de7170     140702874759536        r8  0x7171e0           7434720              * rip    0x7ff7f0de1459     <main+1>
  rbx 0x7ff7f0de7040     140702874759232        r9  0x7136f8           7419640                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd11607ff99a5     229892553677221        cs     0x33               51
  rdx 0x70def0           7397104                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7f0de1490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0a    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7f0de7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7f0de1458` and is now `0x7ff7f0de1459`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 de f0 f7 7f 00 00`. As a number that is `0x7ff7f0de7040`.

#### Step 2 of 41, line 86: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1459 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de7170     140702874759536        r8  0x7171e0           7434720              * rip    0x7ff7f0de145d     <main+5>
  rbx 0x7ff7f0de7040     140702874759232        r9  0x7136f8           7419640                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd11607ff99a5     229892553677221        cs     0x33               51
  rdx 0x70def0           7397104                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f0de7040
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0a    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff7f0de1459` and is now `0x7ff7f0de145d`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 41, line 87: `lea rbx, [Things]`

*load address of the first thing*

```text
(gdb) x/i $rip
=> 0x7ff7f0de145d <main+5>:    lea    rbx,[rip+0x1b9c]        # 0x7ff7f0de3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de7170     140702874759536        r8  0x7171e0           7434720              * rip    0x7ff7f0de1464     <main.main_Next>
* rbx 0x7ff7f0de3000     140702874742784        r9  0x7136f8           7419640                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd11607ff99a5     229892553677221        cs     0x33               51
  rdx 0x70def0           7397104                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f0de7040
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0a    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7f0de3000` goes into `rbx`. This is the address of `Things`.
- **Registers:**  `rbx` was `0x7ff7f0de7040` and is now `0x7ff7f0de3000`. `rip` was `0x7ff7f0de145d` and is now `0x7ff7f0de1464`. The instruction is 7 bytes long (`48 8d 1d 9c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 41, line 89: `mov rcx, rbx`

*load address of the thing*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1464 <main.main_Next>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de7170     140702874759536        r8  0x7171e0           7434720              * rip    0x7ff7f0de1467     <main.main_Next+3>
  rbx 0x7ff7f0de3000     140702874742784        r9  0x7136f8           7419640                eflags 0x206              [ PF IF ]
* rcx 0x7ff7f0de3000     140702874742784        r10 0xd11607ff99a5     229892553677221        cs     0x33               51
  rdx 0x70def0           7397104                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f0de7040
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0a    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is `0x7ff7f0de3000`. Before, `rcx` held `1`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7f0de3000`. `rip` was `0x7ff7f0de1464` and is now `0x7ff7f0de1467`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 41, line 90: `call [rbx+Thing.think]`

*let it think*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1467 <main.main_Next+3>:    call   QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de7170     140702874759536        r8  0x7171e0           7434720              * rip    0x7ff7f0de1450     <Walk.Walk_Move>
  rbx 0x7ff7f0de3000     140702874742784        r9  0x7136f8           7419640                eflags 0x206              [ PF IF ]
  rcx 0x7ff7f0de3000     140702874742784        r10 0xd11607ff99a5     229892553677221        cs     0x33               51
  rdx 0x70def0           7397104                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f0de1469    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f0de7040    0x00007ff7f0de7040
0x5ffe88:    0x00007ff7f0de10c9    0x00007ff700000002
(gdb) x/8xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0a    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7f0de3000`. That is the address: `0x7ff7f0de3000`. That is the place that we call `Things`. It does two things. First it writes the way back onto the stack: `0x7ff7f0de1469`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `[rbx+Thing.think]`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7f0de1467` and is now `0x7ff7f0de1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f0de3000` (`Things`): `50 14 de f0 f7 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff7f0de1450`.

#### Step 6 of 41, line 59: `mov eax, [rcx+Thing.speed]`

*load the speed*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1450 <Walk.Walk_Move>:    mov    eax,DWORD PTR [rcx+0xc]
(gdb) x/4xb 0x7ff7f0de300c
0x7ff7f0de300c <__data_start__+12>:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r8  0x7171e0           7434720              * rip    0x7ff7f0de1453     <Walk.Walk_Move+3>
  rbx 0x7ff7f0de3000     140702874742784        r9  0x7136f8           7419640                eflags 0x206              [ PF IF ]
  rcx 0x7ff7f0de3000     140702874742784        r10 0xd11607ff99a5     229892553677221        cs     0x33               51
  rdx 0x70def0           7397104                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f0de1469    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f0de7040    0x00007ff7f0de7040
0x5ffe88:    0x00007ff7f0de10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7f0de300c
0x7ff7f0de300c <__data_start__+12>:    0x03    0x00    0x00    0x00
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0a    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7f0de3000`. It calculates `rcx+0xc` and gets `0x7ff7f0de300c`. That is the place that we call `Things+12`. It copies 4 bytes from the memory at `[rcx+Thing.speed]` into `eax`. The number is `3`. Before, `eax` held `0xf0de7170`. That old number is gone now. The memory at `[rcx+Thing.speed]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7f0de7170` and is now `0x3`. `rip` was `0x7ff7f0de1450` and is now `0x7ff7f0de1453`. The instruction is 3 bytes long (`8b 41 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f0de300c` (`Things+12`): `03 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `3`.

#### Step 7 of 41, line 60: `add [rcx+Thing.x], eax`

*move it*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1453 <Walk.Walk_Move+3>:    add    DWORD PTR [rcx+0x8],eax
(gdb) x/4xb 0x7ff7f0de3008
0x7ff7f0de3008 <__data_start__+8>:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7171e0           7434720              * rip    0x7ff7f0de1456     <Walk.Walk_Move+6>
  rbx 0x7ff7f0de3000     140702874742784        r9  0x7136f8           7419640              * eflags 0x202              [ IF ]
  rcx 0x7ff7f0de3000     140702874742784        r10 0xd11607ff99a5     229892553677221        cs     0x33               51
  rdx 0x70def0           7397104                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f0de1469    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7f0de7040    0x00007ff7f0de7040
0x5ffe88:    0x00007ff7f0de10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7f0de3008
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7f0de3000`. It calculates `rcx+0x8` and gets `0x7ff7f0de3008`. That is the place that we call `Things+8`. The memory at `[rcx+Thing.x]` held 10 (in hex `0xa`). `eax` holds `3`. The processor calculates 10 + 3 = 13 and puts the result into the memory at `[rcx+Thing.x]`.
- **Registers:**  `rip` was `0x7ff7f0de1453` and is now `0x7ff7f0de1456`. The instruction is 3 bytes long (`01 41 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7f0de3008` (`Things+8`) were `0a 00 00 00` and are now `0d 00 00 00`. The lowest byte stands first. As a number that is 13 (in hex `0xd`).

#### Step 8 of 41, line 61: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1456 <Walk.Walk_Move+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7171e0           7434720              * rip    0x7ff7f0de1469     <main.main_Next+5>
  rbx 0x7ff7f0de3000     140702874742784        r9  0x7136f8           7419640                eflags 0x202              [ IF ]
  rcx 0x7ff7f0de3000     140702874742784        r10 0xd11607ff99a5     229892553677221        cs     0x33               51
  rdx 0x70def0           7397104                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f0de7040
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7f0de1469`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7f0de1456` and is now `0x7ff7f0de1469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `69 14 de f0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 9 of 41, line 91: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1469 <main.main_Next+5>:    lea    rcx,[rip+0x1bc0]        # 0x7ff7f0de3030 <Things_End>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7171e0           7434720              * rip    0x7ff7f0de1470     <main.main_Next+12>
  rbx 0x7ff7f0de3000     140702874742784        r9  0x7136f8           7419640                eflags 0x202              [ IF ]
* rcx 0x7ff7f0de3030     140702874742832        r10 0xd11607ff99a5     229892553677221        cs     0x33               51
  rdx 0x70def0           7397104                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f0de7040
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7f0de3030` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ff7f0de3000` and is now `0x7ff7f0de3030`. `rip` was `0x7ff7f0de1469` and is now `0x7ff7f0de1470`. The instruction is 7 bytes long (`48 8d 0d c0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 41, line 92: `mov edx, [rbx+Thing.x]`

*load its column*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1470 <main.main_Next+12>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff7f0de3008
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7171e0           7434720              * rip    0x7ff7f0de1473     <main.main_Next+15>
  rbx 0x7ff7f0de3000     140702874742784        r9  0x7136f8           7419640                eflags 0x202              [ IF ]
  rcx 0x7ff7f0de3030     140702874742832        r10 0xd11607ff99a5     229892553677221        cs     0x33               51
* rdx 0xd                13                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7f0de7040
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7f0de3008
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7f0de3000`. It calculates `rbx+0x8` and gets `0x7ff7f0de3008`. That is the place that we call `Things+8`. It copies 4 bytes from the memory at `[rbx+Thing.x]` into `edx`. The number is 13 (in hex `0xd`). Before, `edx` held `0x70def0`. That old number is gone now. The memory at `[rbx+Thing.x]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x70def0` and is now `0xd`. `rip` was `0x7ff7f0de1470` and is now `0x7ff7f0de1473`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f0de3008` (`Things+8`): `0d 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 13 (in hex `0xd`).

#### Step 11 of 41, line 93: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1473 <main.main_Next+15>:    call   0x7ff7f0de25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1478     <main.main_Next+20>
  rbx 0x7ff7f0de3000     140702874742784      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000000d
0x5ffe70:    0x00000000007171e0    0x00000000007136f8
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5`. `rcx` was `0x7ff7f0de3030` and is now `0x5ffdb0`. `rdx` was `0xd` and is now `0x10000`. `r8` was `0x7171e0` and is now `0x7ffffffffffffffc`. `r9` was `0x7136f8` and is now `0x2042`. `r10` was `0xd11607ff99a5` and is now `0x5ffa7e`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7f0de1473` and is now `0x7ff7f0de1478`. The instruction is 5 bytes long (`e8 68 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 41, line 94: `add rbx, Thing_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1478 <main.main_Next+20>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de147c     <main.main_Next+24>
* rbx 0x7ff7f0de3010     140702874742800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000000d
0x5ffe70:    0x00000000007171e0    0x00000000007136f8
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7f0de3000`. The processor calculates 0x7ff7f0de3000 + 16 = 0x7ff7f0de3010 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7f0de3000` and is now `0x7ff7f0de3010`. `rip` was `0x7ff7f0de1478` and is now `0x7ff7f0de147c`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 41, line 95: `lea rax, [Things_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff7f0de147c <main.main_Next+24>:    lea    rax,[rip+0x1bad]        # 0x7ff7f0de3030 <Things_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1483     <main.main_Next+31>
  rbx 0x7ff7f0de3010     140702874742800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000000d
0x5ffe70:    0x00000000007171e0    0x00000000007136f8
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7f0de3030` goes into `rax`. This is the address of `Text`.
- **Registers:**  `rax` was `0x5` and is now `0x7ff7f0de3030`. `rip` was `0x7ff7f0de147c` and is now `0x7ff7f0de1483`. The instruction is 7 bytes long (`48 8d 05 ad 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 41, line 96: `cmp rbx, rax`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1483 <main.main_Next+31>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1486     <main.main_Next+34>
  rbx 0x7ff7f0de3010     140702874742800        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000000d
0x5ffe70:    0x00000000007171e0    0x00000000007136f8
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7f0de3010`, with `rax`, which holds `0x7ff7f0de3030`. Secretly it subtracts: 0x7ff7f0de3010 − 0x7ff7f0de3030 = -32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f0de1483` and is now `0x7ff7f0de1486`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 41, line 97: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1486 <main.main_Next+34>:    jb     0x7ff7f0de1464 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1464     <main.main_Next>
  rbx 0x7ff7f0de3010     140702874742800        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000000d
0x5ffe70:    0x00000000007171e0    0x00000000007136f8
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7f0de1486` and is now `0x7ff7f0de1464`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 41, line 89: `mov rcx, rbx`

*load address of the thing*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1464 <main.main_Next>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1467     <main.main_Next+3>
  rbx 0x7ff7f0de3010     140702874742800        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff7f0de3010     140702874742800        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000000d
0x5ffe70:    0x00000000007171e0    0x00000000007136f8
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is `0x7ff7f0de3010`. Before, `rcx` held `0x5ffdb0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7f0de3010`. `rip` was `0x7ff7f0de1464` and is now `0x7ff7f0de1467`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 41, line 90: `call [rbx+Thing.think]`

*let it think*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1467 <main.main_Next+3>:    call   QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7f0de3010
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1457     <Sleep_On.Sleep_On_…
  rbx 0x7ff7f0de3010     140702874742800        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff7f0de3010     140702874742800        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f0de1469    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000000d    0x00000000007171e0
0x5ffe78:    0x00000000007136f8    0x00007ff7f0de7040
0x5ffe88:    0x00007ff7f0de10c9    0x00007ff700000002
(gdb) x/8xb 0x7ff7f0de3010
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7f0de3010`. That is the address: `0x7ff7f0de3010`. That is the place that we call `Things+16`. It does two things. First it writes the way back onto the stack: `0x7ff7f0de1469`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `[rbx+Thing.think]`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7f0de1467` and is now `0x7ff7f0de1457`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f0de3010` (`Things+16`): `57 14 de f0 f7 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff7f0de1457`.

#### Step 18 of 41, line 73: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1457 <Sleep_On.Sleep_On_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1469     <main.main_Next+5>
  rbx 0x7ff7f0de3010     140702874742800        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff7f0de3010     140702874742800        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000000d
0x5ffe70:    0x00000000007171e0    0x00000000007136f8
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7f0de1469`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7f0de1457` and is now `0x7ff7f0de1469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `69 14 de f0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 19 of 41, line 91: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1469 <main.main_Next+5>:    lea    rcx,[rip+0x1bc0]        # 0x7ff7f0de3030 <Things_End>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1470     <main.main_Next+12>
  rbx 0x7ff7f0de3010     140702874742800        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff7f0de3030     140702874742832        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000000d
0x5ffe70:    0x00000000007171e0    0x00000000007136f8
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7f0de3030` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ff7f0de3010` and is now `0x7ff7f0de3030`. `rip` was `0x7ff7f0de1469` and is now `0x7ff7f0de1470`. The instruction is 7 bytes long (`48 8d 0d c0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 41, line 92: `mov edx, [rbx+Thing.x]`

*load its column*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1470 <main.main_Next+12>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff7f0de3018
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1473     <main.main_Next+15>
  rbx 0x7ff7f0de3010     140702874742800        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff7f0de3030     140702874742832        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x14               20                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000000d
0x5ffe70:    0x00000000007171e0    0x00000000007136f8
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7f0de3018
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7f0de3010`. It calculates `rbx+0x8` and gets `0x7ff7f0de3018`. That is the place that we call `Things+24`. It copies 4 bytes from the memory at `[rbx+Thing.x]` into `edx`. The number is 20 (in hex `0x14`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Thing.x]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x14`. `rip` was `0x7ff7f0de1470` and is now `0x7ff7f0de1473`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f0de3018` (`Things+24`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 21 of 41, line 93: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1473 <main.main_Next+15>:    call   0x7ff7f0de25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1478     <main.main_Next+20>
  rbx 0x7ff7f0de3010     140702874742800        r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000014
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7f0de3030` and is now `0x5`. `rcx` was `0x7ff7f0de3030` and is now `0x5ffdb0`. `rdx` was `0x14` and is now `0x10000`. `rip` was `0x7ff7f0de1473` and is now `0x7ff7f0de1478`. The instruction is 5 bytes long (`e8 68 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 41, line 94: `add rbx, Thing_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1478 <main.main_Next+20>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de147c     <main.main_Next+24>
* rbx 0x7ff7f0de3020     140702874742816        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000014
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7f0de3010`. The processor calculates 0x7ff7f0de3010 + 16 = 0x7ff7f0de3020 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7f0de3010` and is now `0x7ff7f0de3020`. `rip` was `0x7ff7f0de1478` and is now `0x7ff7f0de147c`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 41, line 95: `lea rax, [Things_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff7f0de147c <main.main_Next+24>:    lea    rax,[rip+0x1bad]        # 0x7ff7f0de3030 <Things_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1483     <main.main_Next+31>
  rbx 0x7ff7f0de3020     140702874742816        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000014
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7f0de3030` goes into `rax`. This is the address of `Text`.
- **Registers:**  `rax` was `0x5` and is now `0x7ff7f0de3030`. `rip` was `0x7ff7f0de147c` and is now `0x7ff7f0de1483`. The instruction is 7 bytes long (`48 8d 05 ad 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 41, line 96: `cmp rbx, rax`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1483 <main.main_Next+31>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1486     <main.main_Next+34>
  rbx 0x7ff7f0de3020     140702874742816        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000014
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7f0de3020`, with `rax`, which holds `0x7ff7f0de3030`. Secretly it subtracts: 0x7ff7f0de3020 − 0x7ff7f0de3030 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f0de1483` and is now `0x7ff7f0de1486`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 41, line 97: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1486 <main.main_Next+34>:    jb     0x7ff7f0de1464 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1464     <main.main_Next>
  rbx 0x7ff7f0de3020     140702874742816        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000014
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7f0de1486` and is now `0x7ff7f0de1464`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 41, line 89: `mov rcx, rbx`

*load address of the thing*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1464 <main.main_Next>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1467     <main.main_Next+3>
  rbx 0x7ff7f0de3020     140702874742816        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x7ff7f0de3020     140702874742816        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000014
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is `0x7ff7f0de3020`. Before, `rcx` held `0x5ffdb0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7f0de3020`. `rip` was `0x7ff7f0de1464` and is now `0x7ff7f0de1467`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 41, line 90: `call [rbx+Thing.think]`

*let it think*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1467 <main.main_Next+3>:    call   QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7f0de3020
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1450     <Walk.Walk_Move>
  rbx 0x7ff7f0de3020     140702874742816        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f0de3020     140702874742816        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f0de1469    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000014    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff7f0de7040
0x5ffe88:    0x00007ff7f0de10c9    0x00007ff700000002
(gdb) x/8xb 0x7ff7f0de3020
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7f0de3020`. That is the address: `0x7ff7f0de3020`. That is the place that we call `Things+32`. It does two things. First it writes the way back onto the stack: `0x7ff7f0de1469`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `[rbx+Thing.think]`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7f0de1467` and is now `0x7ff7f0de1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f0de3020` (`Things+32`): `50 14 de f0 f7 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff7f0de1450`.

#### Step 28 of 41, line 59: `mov eax, [rcx+Thing.speed]`

*load the speed*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1450 <Walk.Walk_Move>:    mov    eax,DWORD PTR [rcx+0xc]
(gdb) x/4xb 0x7ff7f0de302c
0x7ff7f0de302c <__data_start__+44>:    0xfc    0xff    0xff    0xff
(gdb) stepi
(gdb) info registers
* rax 0xfffffffc         4294967292             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1453     <Walk.Walk_Move+3>
  rbx 0x7ff7f0de3020     140702874742816        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7f0de3020     140702874742816        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f0de1469    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000014    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff7f0de7040
0x5ffe88:    0x00007ff7f0de10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7f0de302c
0x7ff7f0de302c <__data_start__+44>:    0xfc    0xff    0xff    0xff
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7f0de3020`. It calculates `rcx+0xc` and gets `0x7ff7f0de302c`. That is the place that we call `Things+44`. It copies 4 bytes from the memory at `[rcx+Thing.speed]` into `eax`. The number is `0xfffffffc` (with a sign that is -4). Before, `eax` held `0xf0de3030`. That old number is gone now. The memory at `[rcx+Thing.speed]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7f0de3030` and is now `0xfffffffc`. `rip` was `0x7ff7f0de1450` and is now `0x7ff7f0de1453`. The instruction is 3 bytes long (`8b 41 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f0de302c` (`Things+44`): `fc ff ff ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xfffffffc` (with a sign that is -4).

#### Step 29 of 41, line 60: `add [rcx+Thing.x], eax`

*move it*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1453 <Walk.Walk_Move+3>:    add    DWORD PTR [rcx+0x8],eax
(gdb) x/4xb 0x7ff7f0de3028
0x7ff7f0de3028 <__data_start__+40>:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xfffffffc         4294967292             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1456     <Walk.Walk_Move+6>
  rbx 0x7ff7f0de3020     140702874742816        r9  0x2042             8258                 * eflags 0x213              [ CF AF IF ]
  rcx 0x7ff7f0de3020     140702874742816        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7f0de1469    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000014    0x7ffffffffffffffc
0x5ffe78:    0x0000000000002042    0x00007ff7f0de7040
0x5ffe88:    0x00007ff7f0de10c9    0x00007ff700000002
(gdb) x/4xb 0x7ff7f0de3028
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff7f0de3020`. It calculates `rcx+0x8` and gets `0x7ff7f0de3028`. That is the place that we call `Things+40`. The memory at `[rcx+Thing.x]` held 30 (in hex `0x1e`). `eax` holds `0xfffffffc` (with a sign that is -4). The processor calculates 30 + -4 = 26 and puts the result into the memory at `[rcx+Thing.x]`.
- **Registers:**  `rip` was `0x7ff7f0de1453` and is now `0x7ff7f0de1456`. The instruction is 3 bytes long (`01 41 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7f0de3028` (`Things+40`) were `1e 00 00 00` and are now `1a 00 00 00`. The lowest byte stands first. As a number that is 26 (in hex `0x1a`).

#### Step 30 of 41, line 61: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1456 <Walk.Walk_Move+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xfffffffc         4294967292             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1469     <main.main_Next+5>
  rbx 0x7ff7f0de3020     140702874742816        r9  0x2042             8258                   eflags 0x213              [ CF AF IF ]
  rcx 0x7ff7f0de3020     140702874742816        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000014
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7f0de1469`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7f0de1456` and is now `0x7ff7f0de1469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `69 14 de f0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 41, line 91: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1469 <main.main_Next+5>:    lea    rcx,[rip+0x1bc0]        # 0x7ff7f0de3030 <Things_End>
(gdb) stepi
(gdb) info registers
  rax 0xfffffffc         4294967292             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1470     <main.main_Next+12>
  rbx 0x7ff7f0de3020     140702874742816        r9  0x2042             8258                   eflags 0x213              [ CF AF IF ]
* rcx 0x7ff7f0de3030     140702874742832        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000014
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7f0de3030` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ff7f0de3020` and is now `0x7ff7f0de3030`. `rip` was `0x7ff7f0de1469` and is now `0x7ff7f0de1470`. The instruction is 7 bytes long (`48 8d 0d c0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 41, line 92: `mov edx, [rbx+Thing.x]`

*load its column*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1470 <main.main_Next+12>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff7f0de3028
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xfffffffc         4294967292             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1473     <main.main_Next+15>
  rbx 0x7ff7f0de3020     140702874742816        r9  0x2042             8258                   eflags 0x213              [ CF AF IF ]
  rcx 0x7ff7f0de3030     140702874742832        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x1a               26                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000014
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7f0de3028
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7f0de3020`. It calculates `rbx+0x8` and gets `0x7ff7f0de3028`. That is the place that we call `Things+40`. It copies 4 bytes from the memory at `[rbx+Thing.x]` into `edx`. The number is 26 (in hex `0x1a`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Thing.x]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1a`. `rip` was `0x7ff7f0de1470` and is now `0x7ff7f0de1473`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f0de3028` (`Things+40`): `1a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 26 (in hex `0x1a`).

#### Step 33 of 41, line 93: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1473 <main.main_Next+15>:    call   0x7ff7f0de25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1478     <main.main_Next+20>
  rbx 0x7ff7f0de3020     140702874742816        r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000001a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xfffffffc` and is now `0x5`. `rcx` was `0x7ff7f0de3030` and is now `0x5ffdb0`. `rdx` was `0x1a` and is now `0x10000`. `rip` was `0x7ff7f0de1473` and is now `0x7ff7f0de1478`. The instruction is 5 bytes long (`e8 68 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 41, line 94: `add rbx, Thing_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1478 <main.main_Next+20>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de147c     <main.main_Next+24>
* rbx 0x7ff7f0de3030     140702874742832        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000001a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7f0de3020`. The processor calculates 0x7ff7f0de3020 + 16 = 0x7ff7f0de3030 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7f0de3020` and is now `0x7ff7f0de3030`. `rip` was `0x7ff7f0de1478` and is now `0x7ff7f0de147c`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 41, line 95: `lea rax, [Things_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff7f0de147c <main.main_Next+24>:    lea    rax,[rip+0x1bad]        # 0x7ff7f0de3030 <Things_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1483     <main.main_Next+31>
  rbx 0x7ff7f0de3030     140702874742832        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000001a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7f0de3030` goes into `rax`. This is the address of `Text`.
- **Registers:**  `rax` was `0x5` and is now `0x7ff7f0de3030`. `rip` was `0x7ff7f0de147c` and is now `0x7ff7f0de1483`. The instruction is 7 bytes long (`48 8d 05 ad 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 41, line 96: `cmp rbx, rax`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1483 <main.main_Next+31>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1486     <main.main_Next+34>
  rbx 0x7ff7f0de3030     140702874742832        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000001a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7f0de3030`, with `rax`, which holds `0x7ff7f0de3030`. Secretly it subtracts: 0x7ff7f0de3030 − 0x7ff7f0de3030 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7f0de1483` and is now `0x7ff7f0de1486`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 41, line 97: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1486 <main.main_Next+34>:    jb     0x7ff7f0de1464 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f0de3030     140702874742832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de1488     <main.main_Pop_Regi…
  rbx 0x7ff7f0de3030     140702874742832        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000001a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f0de1486` and is now `0x7ff7f0de1488`. The instruction is 2 bytes long (`72 dc`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 41, line 99: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7f0de1488 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de148a     <main.main_Pop_Regi…
  rbx 0x7ff7f0de3030     140702874742832        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000001a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf0de3030` (with a sign that is -253874128).
- **Registers:**  `rax` was `0x7ff7f0de3030` and is now `0x0`. `rip` was `0x7ff7f0de1488` and is now `0x7ff7f0de148a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 41, line 100: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f0de148a <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de148e     <main.main_Pop_Regi…
  rbx 0x7ff7f0de3030     140702874742832        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7f0de7040    0x00007ff7f0de10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7f0de1490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff7f0de148a` and is now `0x7ff7f0de148e`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 40 of 41, line 101: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f0de148e <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de148f     <main.main_Pop_Regi…
* rbx 0x7ff7f0de7040     140702874759232        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7f0de10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7f0de1490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7f0de7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x7ff7f0de3030` and is now `0x7ff7f0de7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7f0de148e` and is now `0x7ff7f0de148f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 de f0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 41 of 41, line 102: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7f0de148f <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f0de10c9     <__tmainCRTStartup+…
  rbx 0x7ff7f0de7040     140702874759232        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x70def0           7397104                es     0x2b               43
  rbp 0x7ff7f0de7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x70de70           7396976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7f0de1490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/54xb 0x7ff7f0de3000
0x7ff7f0de3000 <__data_start__>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3008 <__data_start__+8>:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x7ff7f0de3010 <__data_start__+16>:    0x57    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3018 <__data_start__+24>:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x7ff7f0de3020 <__data_start__+32>:    0x50    0x14    0xde    0xf0    0xf7    0x7f    0x00    0x00
0x7ff7f0de3028 <__data_start__+40>:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x7ff7f0de3030 <Things_End>:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7f0de10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7f0de148f` and is now `0x7ff7f0de10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 de f0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [36-structs.pdf](../textbook/steps/36-structs.pdf) shows the steps of the other programs of this chapter, too: `broken` (11), `fixed` (11), `gaps` (24), `move` (57), `nearest` (74), `order` (11), `team` (36).

[Back to Week 49](WEEK049.md)
