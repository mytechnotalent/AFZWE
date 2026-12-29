# Week 51a: Every Line and Every Step in GDB

This is the second notebook of [Week 51](WEEK051.md), *The Heap: malloc, free and Four Classic Mistakes*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `room.asm`: the source code

```nasm
;
; FILE: room.asm
;
; DESCRIPTION:
; Asks the heap for a room and gives it back.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d + %d = %d", 10, 0                               ; line for the numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Uses a room for three numbers.
;
; @details The address is only known while the program runs.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 12                                             ; load the size in bytes
  call      malloc                                              ; ask for a room
  cmp       rax, 0                                              ; was there no room?
  je        .main_Pop_Registers                                 ; then stop
  mov       rbx, rax                                            ; keep the address
  mov       dword [rbx], 30                                     ; store the first number
  mov       dword [rbx+4], 12                                   ; store the second number
  mov       dword [rbx+8], 42                                   ; store the sum
  mov       edx, [rbx]                                          ; load the first number
  mov       r8d, [rbx+4]                                        ; load the second number
  mov       r9d, [rbx+8]                                        ; load the sum
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  mov       rcx, rbx                                            ; load address of the room
  call      free                                                ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                   | **What it does**                                             |
| -------- | -------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`              | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern free`              | `free` is not in this file. The linker finds it in a library. |
| 15       | `extern malloc`            | `malloc` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`            | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`              | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 24       | `section .data`            | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Text:`                    | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "%d + %d = %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`            | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `main:`                    | The function `main` begins here. What it does: Uses a room for three numbers. |
| 43       | `.main_Push_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 44       | `push rbx`                 | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 45       | `sub rsp, 32`              | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 46       | `mov ecx, 12`              | It puts the number 12 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 47       | `call malloc`              | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gives room on the heap. |
| 48       | `cmp rax, 0`               | It compares the number in `rax` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 49       | `je .main_Pop_Registers`   | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 50       | `mov rbx, rax`             | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 51       | `mov dword [rbx], 30`      | It copies the number 30 into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 52       | `mov dword [rbx+4], 12`    | It copies the number 12 into the memory at the address in `rbx` plus 4 (4 bytes). The old number there is gone. No flag changes. |
| 53       | `mov dword [rbx+8], 42`    | It copies the number 42 into the memory at the address in `rbx` plus 8 (4 bytes). The old number there is gone. No flag changes. |
| 54       | `mov edx, [rbx]`           | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 55       | `mov r8d, [rbx+4]`         | It goes to the memory at the address in `rbx` plus 4, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 56       | `mov r9d, [rbx+8]`         | It goes to the memory at the address in `rbx` plus 8, reads 4 bytes and copies them into `r9d`. The memory keeps its number. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 57       | `lea rcx, [Text]`          | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `call printf`              | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 59       | `mov rcx, rbx`             | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 60       | `call free`                | It calls the function `free`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `free`. When `free` is done, its `ret` comes back to the next line. What `free` does: gives room back to the heap. |
| 61       | `.main_Pop_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 62       | `xor eax, eax`             | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 63       | `add rsp, 32`              | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 64       | `pop rbx`                  | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 65       | `ret`                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `room` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK051
PS> nasm -f win64 room.asm
PS> gcc room.obj -o room.exe
PS> gdb -q .\room.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7a23f1450 in main ()
(gdb) x/i $rip
=> 0x7ff7a23f1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 51 room
```

#### Step 1 of 21, line 44: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a23f1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a23f7170     140701555716464        r8  0x6971c0           6910400              * rip    0x7ff7a23f1451     <main+1>
  rbx 0x7ff7a23f7040     140701555716160        r9  0x6936b8           6895288                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3a8bf515b092     64372786704530         cs     0x33               51
  rdx 0x68ded0           6872784                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a23f14b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7a23f7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7a23f1450` and is now `0x7ff7a23f1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 3f a2 f7 7f 00 00`. As a number that is `0x7ff7a23f7040`.

#### Step 2 of 21, line 45: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a23f1451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a23f7170     140701555716464        r8  0x6971c0           6910400              * rip    0x7ff7a23f1455     <main+5>
  rbx 0x7ff7a23f7040     140701555716160        r9  0x6936b8           6895288                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3a8bf515b092     64372786704530         cs     0x33               51
  rdx 0x68ded0           6872784                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff7a23f1451` and is now `0x7ff7a23f1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 21, line 46: `mov ecx, 12`

*load the size in bytes*

```text
(gdb) x/i $rip
=> 0x7ff7a23f1455 <main+5>:    mov    ecx,0xc
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a23f7170     140701555716464        r8  0x6971c0           6910400              * rip    0x7ff7a23f145a     <main+10>
  rbx 0x7ff7a23f7040     140701555716160        r9  0x6936b8           6895288                eflags 0x206              [ PF IF ]
* rcx 0xc                12                     r10 0x3a8bf515b092     64372786704530         cs     0x33               51
  rdx 0x68ded0           6872784                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 12 (in hex `0xc`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0xc`. `rip` was `0x7ff7a23f1455` and is now `0x7ff7a23f145a`. The instruction is 5 bytes long (`b9 0c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 21, line 47: `call malloc`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff7a23f145a <main+10>:    call   0x7ff7a23f2848 <malloc>
(gdb) nexti
(gdb) info registers
* rax 0x68df10           6872848              * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f145f     <main+15>
  rbx 0x7ff7a23f7040     140701555716160      * r9  0x680070           6815856              * eflags 0x202              [ IF ]
* rcx 0x680000           6815744              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `malloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 6872848 (in hex `0x68df10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7a23f7170` and is now `0x68df10`. `rcx` was `0xc` and is now `0x680000`. `rdx` was `0x68ded0` and is now `0x10000`. `r8` was `0x6971c0` and is now `0x7ffffffffffffffc`. `r9` was `0x6936b8` and is now `0x680070`. `r10` was `0x3a8bf515b092` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x1`. `rip` was `0x7ff7a23f145a` and is now `0x7ff7a23f145f`. The instruction is 5 bytes long (`e8 e9 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 21, line 48: `cmp rax, 0`

*was there no room?*

```text
(gdb) x/i $rip
=> 0x7ff7a23f145f <main+15>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x68df10           6872848                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f1463     <main+19>
  rbx 0x7ff7a23f7040     140701555716160        r9  0x680070           6815856                eflags 0x202              [ IF ]
  rcx 0x680000           6815744                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `rax`, which holds 6872848 (in hex `0x68df10`), with the number `0`. Secretly it subtracts: 6872848 − 0 = 6872848. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7a23f145f` and is now `0x7ff7a23f1463`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 21, line 49: `je .main_Pop_Registers`

*then stop*

```text
(gdb) x/i $rip
=> 0x7ff7a23f1463 <main+19>:    je     0x7ff7a23f149a <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x68df10           6872848                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f1465     <main+21>
  rbx 0x7ff7a23f7040     140701555716160        r9  0x680070           6815856                eflags 0x202              [ IF ]
  rcx 0x680000           6815744                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7a23f1463` and is now `0x7ff7a23f1465`. The instruction is 2 bytes long (`74 35`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 21, line 50: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff7a23f1465 <main+21>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x68df10           6872848                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f1468     <main+24>
* rbx 0x68df10           6872848                r9  0x680070           6815856                eflags 0x202              [ IF ]
  rcx 0x680000           6815744                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 6872848 (in hex `0x68df10`). Before, `rbx` held `0x7ff7a23f7040`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff7a23f7040` and is now `0x68df10`. `rip` was `0x7ff7a23f1465` and is now `0x7ff7a23f1468`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 21, line 51: `mov dword [rbx], 30`

*store the first number*

```text
(gdb) x/i $rip
=> 0x7ff7a23f1468 <main+24>:    mov    DWORD PTR [rbx],0x1e
(gdb) x/4xb 0x68df10
0x68df10:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x68df10           6872848                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f146e     <main+30>
  rbx 0x68df10           6872848                r9  0x680070           6815856                eflags 0x202              [ IF ]
  rcx 0x680000           6815744                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x68df10
0x68df10:    0x1e    0x00    0x00    0x00
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 6872848 (in hex `0x68df10`). That is the address: `0x68df10`. It puts the number 30 (in hex `0x1e`) into the memory at `[rbx]`. That fills 4 bytes. Before, the memory at `[rbx]` held `0xbaadf00d`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7a23f1468` and is now `0x7ff7a23f146e`. The instruction is 6 bytes long (`c7 03 1e 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x68df10` were `0d f0 ad ba` and are now `1e 00 00 00`. The lowest byte stands first. As a number that is 30 (in hex `0x1e`).

#### Step 9 of 21, line 52: `mov dword [rbx+4], 12`

*store the second number*

```text
(gdb) x/i $rip
=> 0x7ff7a23f146e <main+30>:    mov    DWORD PTR [rbx+0x4],0xc
(gdb) x/4xb 0x68df14
0x68df14:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x68df10           6872848                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f1475     <main+37>
  rbx 0x68df10           6872848                r9  0x680070           6815856                eflags 0x202              [ IF ]
  rcx 0x680000           6815744                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x68df14
0x68df14:    0x0c    0x00    0x00    0x00
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 6872848 (in hex `0x68df10`). It calculates `rbx+0x4` and gets `0x68df14`. It puts the number 12 (in hex `0xc`) into the memory at `[rbx+4]`. That fills 4 bytes. Before, the memory at `[rbx+4]` held `0xbaadf00d`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7a23f146e` and is now `0x7ff7a23f1475`. The instruction is 7 bytes long (`c7 43 04 0c 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x68df14` were `0d f0 ad ba` and are now `0c 00 00 00`. The lowest byte stands first. As a number that is 12 (in hex `0xc`).

#### Step 10 of 21, line 53: `mov dword [rbx+8], 42`

*store the sum*

```text
(gdb) x/i $rip
=> 0x7ff7a23f1475 <main+37>:    mov    DWORD PTR [rbx+0x8],0x2a
(gdb) x/4xb 0x68df18
0x68df18:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x68df10           6872848                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f147c     <main+44>
  rbx 0x68df10           6872848                r9  0x680070           6815856                eflags 0x202              [ IF ]
  rcx 0x680000           6815744                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x68df18
0x68df18:    0x2a    0x00    0x00    0x00
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 6872848 (in hex `0x68df10`). It calculates `rbx+0x8` and gets `0x68df18`. It puts the number 42 (in hex `0x2a`) into the memory at `[rbx+8]`. That fills 4 bytes. Before, the memory at `[rbx+8]` held `0xbaadf00d`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7a23f1475` and is now `0x7ff7a23f147c`. The instruction is 7 bytes long (`c7 43 08 2a 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x68df18` were `0d f0 ad ba` and are now `2a 00 00 00`. The lowest byte stands first. As a number that is 42 (in hex `0x2a`).

#### Step 11 of 21, line 54: `mov edx, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7a23f147c <main+44>:    mov    edx,DWORD PTR [rbx]
(gdb) x/4xb 0x68df10
0x68df10:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x68df10           6872848                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f147e     <main+46>
  rbx 0x68df10           6872848                r9  0x680070           6815856                eflags 0x202              [ IF ]
  rcx 0x680000           6815744                r10 0x1                1                      cs     0x33               51
* rdx 0x1e               30                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x68df10
0x68df10:    0x1e    0x00    0x00    0x00
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 6872848 (in hex `0x68df10`). That is the address: `0x68df10`. It copies 4 bytes from the memory at `[rbx]` into `edx`. The number is 30 (in hex `0x1e`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1e`. `rip` was `0x7ff7a23f147c` and is now `0x7ff7a23f147e`. The instruction is 2 bytes long (`8b 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x68df10`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 12 of 21, line 55: `mov r8d, [rbx+4]`

*load the second number*

```text
(gdb) x/i $rip
=> 0x7ff7a23f147e <main+46>:    mov    r8d,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x68df14
0x68df14:    0x0c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x68df10           6872848              * r8  0xc                12                   * rip    0x7ff7a23f1482     <main+50>
  rbx 0x68df10           6872848                r9  0x680070           6815856                eflags 0x202              [ IF ]
  rcx 0x680000           6815744                r10 0x1                1                      cs     0x33               51
  rdx 0x1e               30                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x68df14
0x68df14:    0x0c    0x00    0x00    0x00
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 6872848 (in hex `0x68df10`). It calculates `rbx+0x4` and gets `0x68df14`. It copies 4 bytes from the memory at `[rbx+4]` into `r8d`. The number is 12 (in hex `0xc`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xc`. `rip` was `0x7ff7a23f147e` and is now `0x7ff7a23f1482`. The instruction is 4 bytes long (`44 8b 43 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x68df14`: `0c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 12 (in hex `0xc`).

#### Step 13 of 21, line 56: `mov r9d, [rbx+8]`

*load the sum*

```text
(gdb) x/i $rip
=> 0x7ff7a23f1482 <main+50>:    mov    r9d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x68df18
0x68df18:    0x2a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x68df10           6872848                r8  0xc                12                   * rip    0x7ff7a23f1486     <main+54>
  rbx 0x68df10           6872848              * r9  0x2a               42                     eflags 0x202              [ IF ]
  rcx 0x680000           6815744                r10 0x1                1                      cs     0x33               51
  rdx 0x1e               30                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x68df18
0x68df18:    0x2a    0x00    0x00    0x00
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 6872848 (in hex `0x68df10`). It calculates `rbx+0x8` and gets `0x68df18`. It copies 4 bytes from the memory at `[rbx+8]` into `r9d`. The number is 42 (in hex `0x2a`). Before, `r9d` held `0x680070`. That old number is gone now. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x680070` and is now `0x2a`. `rip` was `0x7ff7a23f1482` and is now `0x7ff7a23f1486`. The instruction is 4 bytes long (`44 8b 4b 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x68df18`: `2a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 42 (in hex `0x2a`).

#### Step 14 of 21, line 57: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7a23f1486 <main+54>:    lea    rcx,[rip+0x1b73]        # 0x7ff7a23f3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x68df10           6872848                r8  0xc                12                   * rip    0x7ff7a23f148d     <main+61>
  rbx 0x68df10           6872848                r9  0x2a               42                     eflags 0x202              [ IF ]
* rcx 0x7ff7a23f3000     140701555699712        r10 0x1                1                      cs     0x33               51
  rdx 0x1e               30                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a23f7040
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a23f3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x680000` and is now `0x7ff7a23f3000`. `rip` was `0x7ff7a23f1486` and is now `0x7ff7a23f148d`. The instruction is 7 bytes long (`48 8d 0d 73 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 21, line 58: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7a23f148d <main+61>:    call   0x7ff7a23f2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f1492     <main+66>
  rbx 0x68df10           6872848              * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x000000000000001e
0x5ffe70:    0x000000000000000c    0x000000000000002a
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x68df10` and is now `0xd`. `rcx` was `0x7ff7a23f3000` and is now `0x5ffdb0`. `rdx` was `0x1e` and is now `0x10000`. `r8` was `0xc` and is now `0x7ffffffffffffffc`. `r9` was `0x2a` and is now `0x2042`. `r10` was `0x1` and is now `0x5ffa7e`. `r11` was `0x1` and is now `0x5ffcb0`. `rip` was `0x7ff7a23f148d` and is now `0x7ff7a23f1492`. The instruction is 5 bytes long (`e8 6e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 21, line 59: `mov rcx, rbx`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x7ff7a23f1492 <main+66>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f1495     <main+69>
  rbx 0x68df10           6872848                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x68df10           6872848                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x000000000000001e
0x5ffe70:    0x000000000000000c    0x000000000000002a
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 6872848 (in hex `0x68df10`). Before, `rcx` held `0x5ffdb0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x68df10`. `rip` was `0x7ff7a23f1492` and is now `0x7ff7a23f1495`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 21, line 60: `call free`

*give it back*

```text
(gdb) x/i $rip
=> 0x7ff7a23f1495 <main+69>:    call   0x7ff7a23f2840 <free>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f149a     <main.main_Pop_Regi…
  rbx 0x68df10           6872848              * r9  0x68df10           6872848                eflags 0x202              [ IF ]
* rcx 0x680000           6815744              * r10 0x680000           6815744                cs     0x33               51
  rdx 0x10000            65536                * r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x0000000000000000
0x5ffe70:    0x000000000000000c    0x000000000000002a
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `free`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xd` and is now `0x1`. `rcx` was `0x68df10` and is now `0x680000`. `r9` was `0x2042` and is now `0x68df10`. `r10` was `0x5ffa7e` and is now `0x680000`. `r11` was `0x5ffcb0` and is now `0x5ffd10`. `rip` was `0x7ff7a23f1495` and is now `0x7ff7a23f149a`. The instruction is 5 bytes long (`e8 a6 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 21, line 62: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7a23f149a <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f149c     <main.main_Pop_Regi…
  rbx 0x68df10           6872848                r9  0x68df10           6872848              * eflags 0x246              [ PF ZF IF ]
  rcx 0x680000           6815744                r10 0x680000           6815744                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7a23f7040    0x0000000000000000
0x5ffe70:    0x000000000000000c    0x000000000000002a
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7a23f149a` and is now `0x7ff7a23f149c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 21, line 63: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a23f149c <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f14a0     <main.main_Pop_Regi…
  rbx 0x68df10           6872848                r9  0x68df10           6872848              * eflags 0x202              [ IF ]
  rcx 0x680000           6815744                r10 0x680000           6815744                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7a23f7040    0x00007ff7a23f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a23f14b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff7a23f149c` and is now `0x7ff7a23f14a0`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 20 of 21, line 64: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a23f14a0 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f14a1     <main.main_Pop_Regi…
* rbx 0x7ff7a23f7040     140701555716160        r9  0x68df10           6872848                eflags 0x202              [ IF ]
  rcx 0x680000           6815744                r10 0x680000           6815744                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a23f10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a23f14b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7a23f7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x68df10` and is now `0x7ff7a23f7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7a23f14a0` and is now `0x7ff7a23f14a1`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 3f a2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 21 of 21, line 65: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7a23f14a1 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a23f10c9     <__tmainCRTStartup+…
  rbx 0x7ff7a23f7040     140701555716160        r9  0x68df10           6872848                eflags 0x202              [ IF ]
  rcx 0x680000           6815744                r10 0x680000           6815744                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x68ded0           6872784                es     0x2b               43
  rbp 0x7ff7a23f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x68de50           6872656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a23f14b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/14xb 0x7ff7a23f3000
0x7ff7a23f3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7a23f3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7a23f10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7a23f14a1` and is now `0x7ff7a23f10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 3f a2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `places.asm`: the source code

```nasm
;
; FILE: places.asm
;
; DESCRIPTION:
; Shows where the four kinds of memory lie.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Fixed:
  dd        1                                                   ; a number in .data
Text:
  db        "%-6s %p", 10, 0                                    ; line for one address
Name_Code:
  db        "code", 0                                           ; name of the first kind
Name_Data:
  db        "data", 0                                           ; name of the second kind
Name_Heap:
  db        "heap", 0                                           ; name of the third kind
Name_Stack:
  db        "stack", 0                                          ; name of the last kind

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows four addresses.
;
; @details They are different each time, because the system moves them.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 16                                             ; load the size of a small room
  call      malloc                                              ; ask for it
  mov       rbx, rax                                            ; keep the address
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_Code]                                    ; load the name
  lea       r8, [main]                                          ; load address of this function
  call      printf                                              ; show it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_Data]                                    ; load the name
  lea       r8, [Fixed]                                         ; load address of the number
  call      printf                                              ; show it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_Heap]                                    ; load the name
  mov       r8, rbx                                             ; load address of the room
  call      printf                                              ; show it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_Stack]                                   ; load the name
  mov       r8, rsp                                             ; load address of the stack
  call      printf                                              ; show it
  mov       rcx, rbx                                            ; load address of the room
  call      free                                                ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 12       | `default rel`           | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern free`           | `free` is not in this file. The linker finds it in a library. |
| 15       | `extern malloc`         | `malloc` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`         | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`           | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 24       | `section .data`         | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Fixed:`                | A name for the memory that follows. In the code, `Fixed` is the address of its first byte, and `[Fixed]` is what lies there. |
| 26       | `dd 1`                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                 | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "%-6s %p", 10, 0`   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Name_Code:`            | A name for the memory that follows. In the code, `Name_Code` is the address of its first byte, and `[Name_Code]` is what lies there. |
| 30       | `db "code", 0`          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Name_Data:`            | A name for the memory that follows. In the code, `Name_Data` is the address of its first byte, and `[Name_Data]` is what lies there. |
| 32       | `db "data", 0`          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Name_Heap:`            | A name for the memory that follows. In the code, `Name_Heap` is the address of its first byte, and `[Name_Heap]` is what lies there. |
| 34       | `db "heap", 0`          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 35       | `Name_Stack:`           | A name for the memory that follows. In the code, `Name_Stack` is the address of its first byte, and `[Name_Stack]` is what lies there. |
| 36       | `db "stack", 0`         | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 42       | `section .text`         | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 52       | `main:`                 | The function `main` begins here. What it does: Shows four addresses. |
| 53       | `.main_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 54       | `push rbx`              | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 55       | `sub rsp, 32`           | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 56       | `mov ecx, 16`           | It puts the number 16 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 57       | `call malloc`           | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gives room on the heap. |
| 58       | `mov rbx, rax`          | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 59       | `lea rcx, [Text]`       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `lea rdx, [Name_Code]`  | It works out the address of `Name_Code` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `lea r8, [main]`        | It works out the address of `main` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 63       | `lea rcx, [Text]`       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `lea rdx, [Name_Data]`  | It works out the address of `Name_Data` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `lea r8, [Fixed]`       | It works out the address of `Fixed` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 67       | `lea rcx, [Text]`       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `lea rdx, [Name_Heap]`  | It works out the address of `Name_Heap` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `mov r8, rbx`           | It copies the number in `rbx` into `r8`. `rbx` keeps its number, the old number in `r8` is gone. No flag changes. |
| 70       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 71       | `lea rcx, [Text]`       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 72       | `lea rdx, [Name_Stack]` | It works out the address of `Name_Stack` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `mov r8, rsp`           | It copies the number in `rsp` into `r8`. `rsp` keeps its number, the old number in `r8` is gone. No flag changes. |
| 74       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 75       | `mov rcx, rbx`          | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 76       | `call free`             | It calls the function `free`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `free`. When `free` is done, its `ret` comes back to the next line. What `free` does: gives room back to the heap. |
| 77       | `.main_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 78       | `xor eax, eax`          | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 79       | `add rsp, 32`           | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 80       | `pop rbx`               | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 81       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `places` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK051
PS> nasm -f win64 places.asm
PS> gcc places.obj -o places.exe
PS> gdb -q .\places.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7d0771450 in main ()
(gdb) x/i $rip
=> 0x7ff7d0771450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 51 places
```

#### Step 1 of 27, line 54: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d0771450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d0777170     140702331138416        r8  0x7271f0           7500272              * rip    0x7ff7d0771451     <main+1>
  rbx 0x7ff7d0777040     140702331138112        r9  0x723718           7485208                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9506af633321     163855944856353        cs     0x33               51
  rdx 0x71def0           7462640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d07714e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7d0777040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7d0771450` and is now `0x7ff7d0771451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 77 d0 f7 7f 00 00`. As a number that is `0x7ff7d0777040`.

#### Step 2 of 27, line 55: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d0771451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d0777170     140702331138416        r8  0x7271f0           7500272              * rip    0x7ff7d0771455     <main+5>
  rbx 0x7ff7d0777040     140702331138112        r9  0x723718           7485208                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9506af633321     163855944856353        cs     0x33               51
  rdx 0x71def0           7462640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d0777040
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff7d0771451` and is now `0x7ff7d0771455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 27, line 56: `mov ecx, 16`

*load the size of a small room*

```text
(gdb) x/i $rip
=> 0x7ff7d0771455 <main+5>:    mov    ecx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d0777170     140702331138416        r8  0x7271f0           7500272              * rip    0x7ff7d077145a     <main+10>
  rbx 0x7ff7d0777040     140702331138112        r9  0x723718           7485208                eflags 0x206              [ PF IF ]
* rcx 0x10               16                     r10 0x9506af633321     163855944856353        cs     0x33               51
  rdx 0x71def0           7462640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d0777040
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x10`. `rip` was `0x7ff7d0771455` and is now `0x7ff7d077145a`. The instruction is 5 bytes long (`b9 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 27, line 57: `call malloc`

*ask for it*

```text
(gdb) x/i $rip
=> 0x7ff7d077145a <main+10>:    call   0x7ff7d0772868 <malloc>
(gdb) nexti
(gdb) info registers
* rax 0x71df30           7462704              * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d077145f     <main+15>
  rbx 0x7ff7d0777040     140702331138112      * r9  0x710070           7405680              * eflags 0x202              [ IF ]
* rcx 0x710000           7405568              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d0777040
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It calls a function that we did not write: `malloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 7462704 (in hex `0x71df30`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7d0777170` and is now `0x71df30`. `rcx` was `0x10` and is now `0x710000`. `rdx` was `0x71def0` and is now `0x10000`. `r8` was `0x7271f0` and is now `0x7ffffffffffffffc`. `r9` was `0x723718` and is now `0x710070`. `r10` was `0x9506af633321` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x1`. `rip` was `0x7ff7d077145a` and is now `0x7ff7d077145f`. The instruction is 5 bytes long (`e8 09 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 27, line 58: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff7d077145f <main+15>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x71df30           7462704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d0771462     <main+18>
* rbx 0x71df30           7462704                r9  0x710070           7405680                eflags 0x202              [ IF ]
  rcx 0x710000           7405568                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d0777040
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 7462704 (in hex `0x71df30`). Before, `rbx` held `0x7ff7d0777040`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff7d0777040` and is now `0x71df30`. `rip` was `0x7ff7d077145f` and is now `0x7ff7d0771462`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 27, line 59: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d0771462 <main+18>:    lea    rcx,[rip+0x1b9b]        # 0x7ff7d0773004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x71df30           7462704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d0771469     <main+25>
  rbx 0x71df30           7462704                r9  0x710070           7405680                eflags 0x202              [ IF ]
* rcx 0x7ff7d0773004     140702331121668        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d0777040
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d0773004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x710000` and is now `0x7ff7d0773004`. `rip` was `0x7ff7d0771462` and is now `0x7ff7d0771469`. The instruction is 7 bytes long (`48 8d 0d 9b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 27, line 60: `lea rdx, [Name_Code]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff7d0771469 <main+25>:    lea    rdx,[rip+0x1b9d]        # 0x7ff7d077300d <Name_Code>
(gdb) stepi
(gdb) info registers
  rax 0x71df30           7462704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d0771470     <main+32>
  rbx 0x71df30           7462704                r9  0x710070           7405680                eflags 0x202              [ IF ]
  rcx 0x7ff7d0773004     140702331121668        r10 0x1                1                      cs     0x33               51
* rdx 0x7ff7d077300d     140702331121677        r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d0777040
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d077300d` goes into `rdx`. This is the address of `Name_Code`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7d077300d`. `rip` was `0x7ff7d0771469` and is now `0x7ff7d0771470`. The instruction is 7 bytes long (`48 8d 15 9d 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 27, line 61: `lea r8, [main]`

*load address of this function*

```text
(gdb) x/i $rip
=> 0x7ff7d0771470 <main+32>:    lea    r8,[rip+0xffffffffffffffd9]        # 0x7ff7d0771450 <main>
(gdb) stepi
(gdb) info registers
  rax 0x71df30           7462704              * r8  0x7ff7d0771450     140702331114576      * rip    0x7ff7d0771477     <main+39>
  rbx 0x71df30           7462704                r9  0x710070           7405680                eflags 0x202              [ IF ]
  rcx 0x7ff7d0773004     140702331121668        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff7d077300d     140702331121677        r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d0777040
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d0771450` goes into `r8`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x7ff7d0771450`. `rip` was `0x7ff7d0771470` and is now `0x7ff7d0771477`. The instruction is 7 bytes long (`4c 8d 05 d9 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 27, line 62: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d0771477 <main+39>:    call   0x7ff7d0772620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d077147c     <main+44>
  rbx 0x71df30           7462704              * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d077300d
0x5ffe70:    0x00007ff7d0771450    0x0000000000710070
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x71df30` and is now `0x18`. `rcx` was `0x7ff7d0773004` and is now `0x5ffdb0`. `rdx` was `0x7ff7d077300d` and is now `0x10000`. `r8` was `0x7ff7d0771450` and is now `0x7ffffffffffffffc`. `r9` was `0x710070` and is now `0x2042`. `r10` was `0x1` and is now `0x5ffa70`. `r11` was `0x1` and is now `0x5ffcb0`. `rip` was `0x7ff7d0771477` and is now `0x7ff7d077147c`. The instruction is 5 bytes long (`e8 a4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 27, line 63: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d077147c <main+44>:    lea    rcx,[rip+0x1b81]        # 0x7ff7d0773004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d0771483     <main+51>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7d0773004     140702331121668        r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d077300d
0x5ffe70:    0x00007ff7d0771450    0x0000000000710070
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d0773004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d0773004`. `rip` was `0x7ff7d077147c` and is now `0x7ff7d0771483`. The instruction is 7 bytes long (`48 8d 0d 81 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 27, line 64: `lea rdx, [Name_Data]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff7d0771483 <main+51>:    lea    rdx,[rip+0x1b88]        # 0x7ff7d0773012 <Name_Data>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d077148a     <main+58>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7d0773004     140702331121668        r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x7ff7d0773012     140702331121682        r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d077300d
0x5ffe70:    0x00007ff7d0771450    0x0000000000710070
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d0773012` goes into `rdx`. This is the address of `Name_Data`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7d0773012`. `rip` was `0x7ff7d0771483` and is now `0x7ff7d077148a`. The instruction is 7 bytes long (`48 8d 15 88 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 27, line 65: `lea r8, [Fixed]`

*load address of the number*

```text
(gdb) x/i $rip
=> 0x7ff7d077148a <main+58>:    lea    r8,[rip+0x1b6f]        # 0x7ff7d0773000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                   * r8  0x7ff7d0773000     140702331121664      * rip    0x7ff7d0771491     <main+65>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7d0773004     140702331121668        r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x7ff7d0773012     140702331121682        r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d077300d
0x5ffe70:    0x00007ff7d0771450    0x0000000000710070
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d0773000` goes into `r8`. This is the address of `Fixed`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x7ff7d0773000`. `rip` was `0x7ff7d077148a` and is now `0x7ff7d0771491`. The instruction is 7 bytes long (`4c 8d 05 6f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 27, line 66: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d0771491 <main+65>:    call   0x7ff7d0772620 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d0771496     <main+70>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d0773012
0x5ffe70:    0x00007ff7d0773000    0x0000000000002042
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7d0773004` and is now `0x5ffdb0`. `rdx` was `0x7ff7d0773012` and is now `0x10000`. `r8` was `0x7ff7d0773000` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff7d0771491` and is now `0x7ff7d0771496`. The instruction is 5 bytes long (`e8 8a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 27, line 67: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d0771496 <main+70>:    lea    rcx,[rip+0x1b67]        # 0x7ff7d0773004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d077149d     <main+77>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7d0773004     140702331121668        r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d0773012
0x5ffe70:    0x00007ff7d0773000    0x0000000000002042
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d0773004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d0773004`. `rip` was `0x7ff7d0771496` and is now `0x7ff7d077149d`. The instruction is 7 bytes long (`48 8d 0d 67 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 27, line 68: `lea rdx, [Name_Heap]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff7d077149d <main+77>:    lea    rdx,[rip+0x1b73]        # 0x7ff7d0773017 <Name_Heap>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d07714a4     <main+84>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7d0773004     140702331121668        r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x7ff7d0773017     140702331121687        r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d0773012
0x5ffe70:    0x00007ff7d0773000    0x0000000000002042
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d0773017` goes into `rdx`. This is the address of `Name_Heap`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7d0773017`. `rip` was `0x7ff7d077149d` and is now `0x7ff7d07714a4`. The instruction is 7 bytes long (`48 8d 15 73 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 27, line 69: `mov r8, rbx`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x7ff7d07714a4 <main+84>:    mov    r8,rbx
(gdb) stepi
(gdb) info registers
  rax 0x18               24                   * r8  0x71df30           7462704              * rip    0x7ff7d07714a7     <main+87>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7d0773004     140702331121668        r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x7ff7d0773017     140702331121687        r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d0773012
0x5ffe70:    0x00007ff7d0773000    0x0000000000002042
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It copies 8 bytes from `rbx` into `r8`. The number is 7462704 (in hex `0x71df30`). Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x71df30`. `rip` was `0x7ff7d07714a4` and is now `0x7ff7d07714a7`. The instruction is 3 bytes long (`49 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 27, line 70: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d07714a7 <main+87>:    call   0x7ff7d0772620 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d07714ac     <main+92>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d0773017
0x5ffe70:    0x000000000071df30    0x0000000000002042
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7d0773004` and is now `0x5ffdb0`. `rdx` was `0x7ff7d0773017` and is now `0x10000`. `r8` was `0x71df30` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff7d07714a7` and is now `0x7ff7d07714ac`. The instruction is 5 bytes long (`e8 74 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 27, line 71: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d07714ac <main+92>:    lea    rcx,[rip+0x1b51]        # 0x7ff7d0773004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d07714b3     <main+99>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7d0773004     140702331121668        r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d0773017
0x5ffe70:    0x000000000071df30    0x0000000000002042
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d0773004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d0773004`. `rip` was `0x7ff7d07714ac` and is now `0x7ff7d07714b3`. The instruction is 7 bytes long (`48 8d 0d 51 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 27, line 72: `lea rdx, [Name_Stack]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff7d07714b3 <main+99>:    lea    rdx,[rip+0x1b62]        # 0x7ff7d077301c <Name_Stack>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d07714ba     <main+106>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7d0773004     140702331121668        r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x7ff7d077301c     140702331121692        r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d0773017
0x5ffe70:    0x000000000071df30    0x0000000000002042
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d077301c` goes into `rdx`. This is the address of `Name_Stack`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7d077301c`. `rip` was `0x7ff7d07714b3` and is now `0x7ff7d07714ba`. The instruction is 7 bytes long (`48 8d 15 62 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 27, line 73: `mov r8, rsp`

*load address of the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d07714ba <main+106>:    mov    r8,rsp
(gdb) stepi
(gdb) info registers
  rax 0x18               24                   * r8  0x5ffe60           6291040              * rip    0x7ff7d07714bd     <main+109>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7d0773004     140702331121668        r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x7ff7d077301c     140702331121692        r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d0773017
0x5ffe70:    0x000000000071df30    0x0000000000002042
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It copies 8 bytes from `rsp` into `r8`. The number is 6291040 (in hex `0x5ffe60`). Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x5ffe60`. `rip` was `0x7ff7d07714ba` and is now `0x7ff7d07714bd`. The instruction is 3 bytes long (`49 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 27, line 74: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d07714bd <main+109>:    call   0x7ff7d0772620 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d07714c2     <main+114>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d077301c
0x5ffe70:    0x00000000005ffe60    0x0000000000002042
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7d0773004` and is now `0x5ffdb0`. `rdx` was `0x7ff7d077301c` and is now `0x10000`. `r8` was `0x5ffe60` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff7d07714bd` and is now `0x7ff7d07714c2`. The instruction is 5 bytes long (`e8 5e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 27, line 75: `mov rcx, rbx`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x7ff7d07714c2 <main+114>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d07714c5     <main+117>
  rbx 0x71df30           7462704                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x71df30           7462704                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff7d077301c
0x5ffe70:    0x00000000005ffe60    0x0000000000002042
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 7462704 (in hex `0x71df30`). Before, `rcx` held `0x5ffdb0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x71df30`. `rip` was `0x7ff7d07714c2` and is now `0x7ff7d07714c5`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 27, line 76: `call free`

*give it back*

```text
(gdb) x/i $rip
=> 0x7ff7d07714c5 <main+117>:    call   0x7ff7d0772860 <free>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d07714ca     <main.main_Pop_Regi…
  rbx 0x71df30           7462704              * r9  0x71df30           7462704                eflags 0x202              [ IF ]
* rcx 0x710000           7405568              * r10 0x710000           7405568                cs     0x33               51
  rdx 0x10000            65536                * r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff700000000
0x5ffe70:    0x00000000005ffe60    0x0000000000002042
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It calls a function that we did not write: `free`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x18` and is now `0x1`. `rcx` was `0x71df30` and is now `0x710000`. `r9` was `0x2042` and is now `0x71df30`. `r10` was `0x5ffa70` and is now `0x710000`. `r11` was `0x5ffcb0` and is now `0x5ffd10`. `rip` was `0x7ff7d07714c5` and is now `0x7ff7d07714ca`. The instruction is 5 bytes long (`e8 96 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 27, line 78: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7d07714ca <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d07714cc     <main.main_Pop_Regi…
  rbx 0x71df30           7462704                r9  0x71df30           7462704              * eflags 0x246              [ PF ZF IF ]
  rcx 0x710000           7405568                r10 0x710000           7405568                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff7d0777040    0x00007ff700000000
0x5ffe70:    0x00000000005ffe60    0x0000000000002042
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7d07714ca` and is now `0x7ff7d07714cc`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 27, line 79: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d07714cc <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d07714d0     <main.main_Pop_Regi…
  rbx 0x71df30           7462704                r9  0x71df30           7462704              * eflags 0x202              [ IF ]
  rcx 0x710000           7405568                r10 0x710000           7405568                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d0777040    0x00007ff7d07710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d07714e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff7d07714cc` and is now `0x7ff7d07714d0`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 26 of 27, line 80: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d07714d0 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d07714d1     <main.main_Pop_Regi…
* rbx 0x7ff7d0777040     140702331138112        r9  0x71df30           7462704                eflags 0x202              [ IF ]
  rcx 0x710000           7405568                r10 0x710000           7405568                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7d07710c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d07714e0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7d0777040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x71df30` and is now `0x7ff7d0777040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7d07714d0` and is now `0x7ff7d07714d1`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 77 d0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 27 of 27, line 81: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7d07714d1 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d07710c9     <__tmainCRTStartup+…
  rbx 0x7ff7d0777040     140702331138112        r9  0x71df30           7462704                eflags 0x202              [ IF ]
  rcx 0x710000           7405568                r10 0x710000           7405568                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd10           6290704                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff7d0777048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d07714e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/34xb 0x7ff7d0773000
0x7ff7d0773000 <__data_start__>:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x7ff7d0773008 <Text+4>:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x7ff7d0773010 <Name_Code+3>:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x7ff7d0773018 <Name_Heap+1>:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x7ff7d0773020 <Name_Stack+4>:    0x6b    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d07710c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7d07714d1` and is now `0x7ff7d07710c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 77 d0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `grow.asm`: the source code

```nasm
;
; FILE: grow.asm
;
; DESCRIPTION:
; A list that grows while the program runs.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern realloc                                                  ; changes the size of a room

global main                                                     ; let the linker see main

struc List                                                      ; a list that can grow
.numbers:
  resq      1                                                   ; address of the room
.count:
  resd      1                                                   ; how many numbers are in it
.places:
  resd      1                                                   ; how many would fit
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "count %2d, places %2d", 10, 0                      ; line for the list
Text_Last:
  db        "last number %d", 10, 0                             ; line for the last number
Numbers:
  dq        0                                                   ; room, comes later
  dd        0, 2                                                ; no number yet, two places

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number at the end of a list.
;
; @details If the room is full, it asks for one with twice as many places.
;
; @param   rcx  address of the list
; @param   edx  the number
; @retval  None
;
Append:
.Append_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep address of the list
  mov       r12d, edx                                           ; keep the number
  mov       eax, [rbx+List.count]                               ; load the count
  cmp       eax, [rbx+List.places]                              ; is the room full?
  jl        .Append_Store                                       ; no, there is a free place
.Append_Grow:
  shl       dword [rbx+List.places], 1                          ; twice as many places
  mov       rcx, [rbx+List.numbers]                             ; load the old room
  mov       edx, [rbx+List.places]                              ; load the places
  shl       rdx, 2                                              ; 4 bytes for each place
  call      realloc                                             ; ask for a larger room
  mov       [rbx+List.numbers], rax                             ; keep the new address
.Append_Store:
  mov       rax, [rbx+List.numbers]                             ; load address of the room
  mov       r10d, [rbx+List.count]                              ; load the count
  mov       [rax+r10*4], r12d                                   ; store the number
  inc       dword [rbx+List.count]                              ; count it
.Append_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts ten numbers into the list.
;
; @details The room has 2, 4, 8 and at last 16 places.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 2*4                                            ; load the size of two places
  call      malloc                                              ; ask for a room
  mov       [Numbers+List.numbers], rax                         ; keep the address
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  lea       rcx, [Numbers]                                      ; load address of the list
  imul      edx, ebx, 100                                       ; make a number
  call      Append                                              ; put it at the end
  mov       edx, [Numbers+List.count]                           ; load the count
  mov       r8d, [Numbers+List.places]                          ; load the places
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next number
  cmp       ebx, 10                                             ; compare with the last one
  jle       .main_Next                                          ; repeat for all
.main_Last:
  mov       rax, [Numbers+List.numbers]                         ; load address of the room
  lea       rcx, [Text_Last]                                    ; load address of the line
  mov       edx, [rax+9*4]                                      ; load number 9
  call      printf                                              ; show it
  mov       rcx, [Numbers+List.numbers]                         ; load address of the room
  call      free                                                ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                            | **What it does**                                             |
| -------- | ----------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                       | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern free`                       | `free` is not in this file. The linker finds it in a library. |
| 15       | `extern malloc`                     | `malloc` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                     | `printf` is not in this file. The linker finds it in a library. |
| 17       | `extern realloc`                    | `realloc` is not in this file. The linker finds it in a library. |
| 19       | `global main`                       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `struc List`                        | It begins the plan of a thing with several fields, called `List`. It makes no bytes. NASM only counts the distances of the fields. |
| 22       | `.numbers:`                         | A name for this place inside the data.                       |
| 23       | `resq 1`                            | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 24       | `.count:`                           | A name for this place inside the data.                       |
| 25       | `resd 1`                            | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 26       | `.places:`                          | A name for this place inside the data.                       |
| 27       | `resd 1`                            | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 28       | `endstruc`                          | The plan ends here. NASM now also knows `List_size`, the number of bytes of one whole thing. |
| 34       | `section .data`                     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 35       | `Text:`                             | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 36       | `db "count %2d, places %2d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `Text_Last:`                        | A name for the memory that follows. In the code, `Text_Last` is the address of its first byte, and `[Text_Last]` is what lies there. |
| 38       | `db "last number %d", 10, 0`        | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 39       | `Numbers:`                          | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 40       | `dq 0`                              | It writes a number into memory. `dq` means 8 bytes for each number. |
| 41       | `dd 0, 2`                           | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 47       | `section .text`                     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 58       | `Append:`                           | The function `Append` begins here. What it does: Puts a number at the end of a list. |
| 59       | `.Append_Push_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Append_Push_Registers`. |
| 60       | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 61       | `push r12`                          | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `sub rsp, 40`                       | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 63       | `mov rbx, rcx`                      | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 64       | `mov r12d, edx`                     | It copies the number in `edx` into `r12d`. `edx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 65       | `mov eax, [rbx+List.count]`         | It goes to the memory at the address in `rbx` plus the distance of the field `List.count`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 66       | `cmp eax, [rbx+List.places]`        | It compares the number in `eax` (4 bytes) with the number in memory at the address in `rbx` plus the distance of the field `List.places`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 67       | `jl .Append_Store`                  | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Append_Store`. If no, it simply goes on with the next line. |
| 68       | `.Append_Grow:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Append_Grow`. |
| 69       | `shl dword [rbx+List.places], 1`    | It moves all bits of the memory at the address in `rbx` plus the distance of the field `List.places` 1 place to the left. Zeros come in at the right. That is the same as multiplying by 2. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 70       | `mov rcx, [rbx+List.numbers]`       | It goes to the memory at the address in `rbx` plus the distance of the field `List.numbers`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 71       | `mov edx, [rbx+List.places]`        | It goes to the memory at the address in `rbx` plus the distance of the field `List.places`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 72       | `shl rdx, 2`                        | It moves all bits of `rdx` 2 places to the left. Zeros come in at the right. That is the same as multiplying by 4. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 73       | `call realloc`                      | It calls the function `realloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `realloc`. When `realloc` is done, its `ret` comes back to the next line. What `realloc` does: changes the size of a room. |
| 74       | `mov [rbx+List.numbers], rax`       | It copies the number in `rax` into the memory at the address in `rbx` plus the distance of the field `List.numbers` (8 bytes). The old number there is gone. No flag changes. |
| 75       | `.Append_Store:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Append_Store`. |
| 76       | `mov rax, [rbx+List.numbers]`       | It goes to the memory at the address in `rbx` plus the distance of the field `List.numbers`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 77       | `mov r10d, [rbx+List.count]`        | It goes to the memory at the address in `rbx` plus the distance of the field `List.count`, reads 4 bytes and copies them into `r10d`. The memory keeps its number. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 78       | `mov [rax+r10*4], r12d`             | It copies the number in `r12d` into the memory at the address in `rax` plus `r10` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 79       | `inc dword [rbx+List.count]`        | It adds 1 to the memory at the address in `rbx` plus the distance of the field `List.count` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 80       | `.Append_Pop_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Append_Pop_Registers`. |
| 81       | `add rsp, 40`                       | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 82       | `pop r12`                           | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 83       | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 84       | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 94       | `main:`                             | The function `main` begins here. What it does: Puts ten numbers into the list. |
| 95       | `.main_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 96       | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 97       | `sub rsp, 32`                       | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 98       | `mov ecx, 2*4`                      | It puts the number `2*4` into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 99       | `call malloc`                       | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gives room on the heap. |
| 100      | `mov [Numbers+List.numbers], rax`   | It copies the number in `rax` into the memory at the address of `Numbers` plus the distance of the field `List.numbers` (8 bytes). The old number there is gone. No flag changes. |
| 101      | `mov ebx, 1`                        | It puts the number 1 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 102      | `.main_Next:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 103      | `lea rcx, [Numbers]`                | It works out the address of `Numbers` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 104      | `imul edx, ebx, 100`                | It multiplies the number in `ebx` by 100 and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 105      | `call Append`                       | It calls the function `Append`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Append`. When `Append` is done, its `ret` comes back to the next line. What `Append` does: Puts a number at the end of a list. |
| 106      | `mov edx, [Numbers+List.count]`     | It goes to the memory at the address of `Numbers` plus the distance of the field `List.count`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 107      | `mov r8d, [Numbers+List.places]`    | It goes to the memory at the address of `Numbers` plus the distance of the field `List.places`, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 108      | `lea rcx, [Text]`                   | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 109      | `call printf`                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 110      | `inc ebx`                           | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 111      | `cmp ebx, 10`                       | It compares the number in `ebx` (4 bytes) with the number 10. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 112      | `jle .main_Next`                    | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 113      | `.main_Last:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Last`. |
| 114      | `mov rax, [Numbers+List.numbers]`   | It goes to the memory at the address of `Numbers` plus the distance of the field `List.numbers`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 115      | `lea rcx, [Text_Last]`              | It works out the address of `Text_Last` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 116      | `mov edx, [rax+9*4]`                | It goes to the memory at the address in `rax` plus `9*4`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 117      | `call printf`                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 118      | `mov rcx, [Numbers+List.numbers]`   | It goes to the memory at the address of `Numbers` plus the distance of the field `List.numbers`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 119      | `call free`                         | It calls the function `free`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `free`. When `free` is done, its `ret` comes back to the next line. What `free` does: gives room back to the heap. |
| 120      | `.main_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 121      | `xor eax, eax`                      | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 122      | `add rsp, 32`                       | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 123      | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 124      | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `grow` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK051
PS> nasm -f win64 grow.asm
PS> gcc grow.obj -o grow.exe
PS> gdb -q .\grow.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6b7841490 in main ()
(gdb) x/i $rip
=> 0x7ff6b7841490 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 51 grow
```

#### Step 1 of 294, line 96: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841490 <main>:    push   rbx
(gdb) stepi
[New Thread 25584.0x2020]
(gdb) info registers
  rax 0x7ff6b7847170     140697617592688        r8  0x656d60           6647136              * rip    0x7ff6b7841491     <main+1>
  rbx 0x7ff6b7847040     140697617592384        r9  0x652dd8           6630872                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xede0d0c624f5     261549831103733        cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6b7841510
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x00
0x7ff6b7843028 <Numbers+1>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6b7847040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6b7841490` and is now `0x7ff6b7841491`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 84 b7 f6 7f 00 00`. As a number that is `0x7ff6b7847040`.

#### Step 2 of 294, line 97: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841491 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b7847170     140697617592688        r8  0x656d60           6647136              * rip    0x7ff6b7841495     <main+5>
  rbx 0x7ff6b7847040     140697617592384        r9  0x652dd8           6630872                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xede0d0c624f5     261549831103733        cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x00
0x7ff6b7843028 <Numbers+1>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff6b7841491` and is now `0x7ff6b7841495`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 294, line 98: `mov ecx, 2*4`

*load the size of two places*

```text
(gdb) x/i $rip
=> 0x7ff6b7841495 <main+5>:    mov    ecx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b7847170     140697617592688        r8  0x656d60           6647136              * rip    0x7ff6b784149a     <main+10>
  rbx 0x7ff6b7847040     140697617592384        r9  0x652dd8           6630872                eflags 0x206              [ PF IF ]
* rcx 0x8                8                      r10 0xede0d0c624f5     261549831103733        cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x00
0x7ff6b7843028 <Numbers+1>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It puts the number `8` into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x8`. `rip` was `0x7ff6b7841495` and is now `0x7ff6b784149a`. The instruction is 5 bytes long (`b9 08 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 294, line 99: `call malloc`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff6b784149a <main+10>:    call   0x7ff6b78428a8 <malloc>
(gdb) nexti
(gdb) info registers
* rax 0x64df10           6610704              * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784149f     <main+15>
  rbx 0x7ff6b7847040     140697617592384      * r9  0x640070           6553712              * eflags 0x202              [ IF ]
* rcx 0x640000           6553600              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x00
0x7ff6b7843028 <Numbers+1>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `malloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 6610704 (in hex `0x64df10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6b7847170` and is now `0x64df10`. `rcx` was `0x8` and is now `0x640000`. `rdx` was `0x64ded0` and is now `0x10000`. `r8` was `0x656d60` and is now `0x7ffffffffffffffc`. `r9` was `0x652dd8` and is now `0x640070`. `r10` was `0xede0d0c624f5` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x1`. `rip` was `0x7ff6b784149a` and is now `0x7ff6b784149f`. The instruction is 5 bytes long (`e8 09 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 294, line 100: `mov [Numbers+List.numbers], rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff6b784149f <main+15>:    mov    QWORD PTR [rip+0x1b81],rax        # 0x7ff6b7843027 <Numbers>
(gdb) x/8xb 0x7ff6b7843027
0x7ff6b7843027 <Numbers>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414a6     <main+22>
  rbx 0x7ff6b7847040     140697617592384        r9  0x640070           6553712                eflags 0x202              [ IF ]
  rcx 0x640000           6553600                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/8xb 0x7ff6b7843027
0x7ff6b7843027 <Numbers>:    0x10    0xdf    0x64    0x00    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b7843027`. That is the place that we call `Numbers`. It copies 8 bytes from `rax` into the memory at `[Numbers+List.numbers]`. The number is 6610704 (in hex `0x64df10`). Before, the memory at `[Numbers+List.numbers]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b784149f` and is now `0x7ff6b78414a6`. The instruction is 7 bytes long (`48 89 05 81 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6b7843027` (`Numbers`) were `00 00 00 00 00 00 00 00` and are now `10 df 64 00 00 00 00 00`. The lowest byte stands first. As a number that is 6610704 (in hex `0x64df10`).

#### Step 6 of 294, line 101: `mov ebx, 1`

*begin with 1*

```text
(gdb) x/i $rip
=> 0x7ff6b78414a6 <main+22>:    mov    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414ab     <main.main_Next>
* rbx 0x1                1                      r9  0x640070           6553712                eflags 0x202              [ IF ]
  rcx 0x640000           6553600                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It puts the number `1` into `ebx`. That fills 4 bytes. Before, `ebx` held `0xb7847040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff6b7847040` and is now `0x1`. `rip` was `0x7ff6b78414a6` and is now `0x7ff6b78414ab`. The instruction is 5 bytes long (`bb 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 294, line 103: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6b78414ab <main.main_Next>:    lea    rcx,[rip+0x1b75]        # 0x7ff6b7843027 <Numbers>
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414b2     <main.main_Next+7>
  rbx 0x1                1                      r9  0x640070           6553712                eflags 0x202              [ IF ]
* rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b7843027` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rcx` was `0x640000` and is now `0x7ff6b7843027`. `rip` was `0x7ff6b78414ab` and is now `0x7ff6b78414b2`. The instruction is 7 bytes long (`48 8d 0d 75 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 294, line 104: `imul edx, ebx, 100`

*make a number*

```text
(gdb) x/i $rip
=> 0x7ff6b78414b2 <main.main_Next+7>:    imul   edx,ebx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414b5     <main.main_Next+10>
  rbx 0x1                1                      r9  0x640070           6553712                eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
* rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It multiplies with a sign: 1 × 100 = 100. The result goes into `edx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x64`. `rip` was `0x7ff6b78414b2` and is now `0x7ff6b78414b5`. The instruction is 3 bytes long (`6b d3 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 294, line 105: `call Append`

*put it at the end*

```text
(gdb) x/i $rip
=> 0x7ff6b78414b5 <main.main_Next+10>:    call   0x7ff6b7841450 <Append.Append_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841450     <Append.Append_Push…
  rbx 0x1                1                      r9  0x640070           6553712                eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b7847040    0x00007ff6b7847040
0x5ffe88:    0x00007ff6b78410c9    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b78414ba`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Append`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6b78414b5` and is now `0x7ff6b7841450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `ba 14 84 b7 f6 7f 00 00`. As a number that is `0x7ff6b78414ba`.

#### Step 10 of 294, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841450 <Append.Append_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841451     <Append.Append_Push…
  rbx 0x1                1                      r9  0x640070           6553712                eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000001    0x00007ff6b78414ba
0x5ffe60:    0x00007ff6b7847040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff6b7841450` and is now `0x7ff6b7841451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 11 of 294, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841451 <Append.Append_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841453     <Append.Append_Push…
  rbx 0x1                1                      r9  0x640070           6553712                eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b7847040    0x00007ff6b7847040
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6b7841451` and is now `0x7ff6b7841453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 12 of 294, line 62: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841453 <Append.Append_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841457     <Append.Append_Push…
  rbx 0x1                1                      r9  0x640070           6553712                eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000008    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff6b7841453` and is now `0x7ff6b7841457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 13 of 294, line 63: `mov rbx, rcx`

*keep address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6b7841457 <Append.Append_Push_Registers+7>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784145a     <Append.Append_Push…
* rbx 0x7ff6b7843027     140697617575975        r9  0x640070           6553712                eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000008    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is `0x7ff6b7843027`. Before, `rbx` held `1`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x1` and is now `0x7ff6b7843027`. `rip` was `0x7ff6b7841457` and is now `0x7ff6b784145a`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 294, line 64: `mov r12d, edx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff6b784145a <Append.Append_Push_Registers+10>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784145d     <Append.Append_Push…
  rbx 0x7ff6b7843027     140697617575975        r9  0x640070           6553712                eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x64               100                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000008    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is 100 (in hex `0x64`). Before, `r12d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x64`. `rip` was `0x7ff6b784145a` and is now `0x7ff6b784145d`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 294, line 65: `mov eax, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6b784145d <Append.Append_Push_Registers+13>:    mov    eax,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841460     <Append.Append_Push…
  rbx 0x7ff6b7843027     140697617575975        r9  0x640070           6553712                eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x64               100                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000008    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0x8` and gets `0x7ff6b784302f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `eax`. The number is `0`. Before, `eax` held `0x64df10`. That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x64df10` and is now `0x0`. `rip` was `0x7ff6b784145d` and is now `0x7ff6b7841460`. The instruction is 3 bytes long (`8b 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b784302f` (`Numbers+8`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 16 of 294, line 66: `cmp eax, [rbx+List.places]`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x7ff6b7841460 <Append.Append_Push_Registers+16>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841463     <Append.Append_Push…
  rbx 0x7ff6b7843027     140697617575975        r9  0x640070           6553712              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x64               100                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000008    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0xc` and gets `0x7ff6b7843033`. That is the place that we call `Numbers+12`. `cmp` compares `eax`, which holds `0`, with the memory at `[rbx+List.places]`, which holds `2`. Secretly it subtracts: 0 − 2 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b7841460` and is now `0x7ff6b7841463`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b7843033` (`Numbers+12`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 17 of 294, line 67: `jl .Append_Store`

*no, there is a free place*

```text
(gdb) x/i $rip
=> 0x7ff6b7841463 <Append.Append_Push_Registers+19>:    jl     0x7ff6b784147a <Append.Append_Store>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784147a     <Append.Append_Stor…
  rbx 0x7ff6b7843027     140697617575975        r9  0x640070           6553712                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x64               100                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000008    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Append_Store`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6b7841463` and is now `0x7ff6b784147a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 294, line 76: `mov rax, [rbx+List.numbers]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x7ff6b784147a <Append.Append_Store>:    mov    rax,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff6b7843027
0x7ff6b7843027 <Numbers>:    0x10    0xdf    0x64    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784147d     <Append.Append_Stor…
  rbx 0x7ff6b7843027     140697617575975        r9  0x640070           6553712                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x64               100                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000008    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff6b78414ba
(gdb) x/8xb 0x7ff6b7843027
0x7ff6b7843027 <Numbers>:    0x10    0xdf    0x64    0x00    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. That is the address: `0x7ff6b7843027`. That is the place that we call `Numbers`. It copies 8 bytes from the memory at `[rbx+List.numbers]` into `rax`. The number is 6610704 (in hex `0x64df10`). Before, `rax` held `0`. That old number is gone now. The memory at `[rbx+List.numbers]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x64df10`. `rip` was `0x7ff6b784147a` and is now `0x7ff6b784147d`. The instruction is 3 bytes long (`48 8b 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b7843027` (`Numbers`): `10 df 64 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6610704 (in hex `0x64df10`).

#### Step 19 of 294, line 77: `mov r10d, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6b784147d <Append.Append_Store+3>:    mov    r10d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841481     <Append.Append_Stor…
  rbx 0x7ff6b7843027     140697617575975        r9  0x640070           6553712                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6b7843027     140697617575975      * r10 0x0                0                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x64               100                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000008    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0x8` and gets `0x7ff6b784302f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `r10d`. The number is `0`. Before, `r10d` held `1`. That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x1` and is now `0x0`. `rip` was `0x7ff6b784147d` and is now `0x7ff6b7841481`. The instruction is 4 bytes long (`44 8b 53 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b784302f` (`Numbers+8`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 20 of 294, line 78: `mov [rax+r10*4], r12d`

*store the number*

```text
(gdb) x/i $rip
=> 0x7ff6b7841481 <Append.Append_Store+7>:    mov    DWORD PTR [rax+r10*4],r12d
(gdb) x/4xb 0x64df10
0x64df10:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841485     <Append.Append_Stor…
  rbx 0x7ff6b7843027     140697617575975        r9  0x640070           6553712                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x0                0                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x64               100                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000008    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff6b78414ba
(gdb) x/4xb 0x64df10
0x64df10:    0x64    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 6610704 (in hex `0x64df10`) and `r10` holds `0`. It calculates `rax+r10*4` and gets `0x64df10`. It copies 4 bytes from `r12d` into the memory at `[rax+r10*4]`. The number is 100 (in hex `0x64`). Before, the memory at `[rax+r10*4]` held `0xbaadf00d`. That old number is gone now. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b7841481` and is now `0x7ff6b7841485`. The instruction is 4 bytes long (`46 89 24 90`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x64df10` were `0d f0 ad ba` and are now `64 00 00 00`. The lowest byte stands first. As a number that is 100 (in hex `0x64`).

#### Step 21 of 294, line 79: `inc dword [rbx+List.count]`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff6b7841485 <Append.Append_Store+11>:    inc    DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841488     <Append.Append_Pop_…
  rbx 0x7ff6b7843027     140697617575975        r9  0x640070           6553712              * eflags 0x203              [ CF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x0                0                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x64               100                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000008    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x01    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0x8` and gets `0x7ff6b784302f`. That is the place that we call `Numbers+8`. The memory at `[rbx+List.count]` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rip` was `0x7ff6b7841485` and is now `0x7ff6b7841488`. The instruction is 3 bytes long (`ff 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6b784302f` (`Numbers+8`) were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 22 of 294, line 81: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841488 <Append.Append_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784148c     <Append.Append_Pop_…
  rbx 0x7ff6b7843027     140697617575975        r9  0x640070           6553712              * eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x0                0                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x64               100                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b7847040    0x00007ff6b7847040
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff6b7841488` and is now `0x7ff6b784148c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 294, line 82: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b784148c <Append.Append_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784148e     <Append.Append_Pop_…
  rbx 0x7ff6b7843027     140697617575975        r9  0x640070           6553712                eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x0                0                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000001    0x00007ff6b78414ba
0x5ffe60:    0x00007ff6b7847040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x64` and is now `0x1`. `rip` was `0x7ff6b784148c` and is now `0x7ff6b784148e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 294, line 83: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b784148e <Append.Append_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784148f     <Append.Append_Pop_…
* rbx 0x1                1                      r9  0x640070           6553712                eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x0                0                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b7847040    0x00007ff6b7847040
0x5ffe88:    0x00007ff6b78410c9    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `1`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x7ff6b7843027` and is now `0x1`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6b784148e` and is now `0x7ff6b784148f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 294, line 84: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b784148f <Append.Append_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414ba     <main.main_Next+15>
  rbx 0x1                1                      r9  0x640070           6553712                eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x0                0                      cs     0x33               51
  rdx 0x64               100                    r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b78414ba`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6b784148f` and is now `0x7ff6b78414ba`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `ba 14 84 b7 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 26 of 294, line 106: `mov edx, [Numbers+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6b78414ba <main.main_Next+15>:    mov    edx,DWORD PTR [rip+0x1b6f]        # 0x7ff6b784302f <Numbers+8>
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414c0     <main.main_Next+21>
  rbx 0x1                1                      r9  0x640070           6553712                eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x0                0                      cs     0x33               51
* rdx 0x1                1                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x01    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b784302f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[Numbers+List.count]` into `edx`. The number is `1`. Before, `edx` held 100 (in hex `0x64`). That old number is gone now. The memory at `[Numbers+List.count]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x64` and is now `0x1`. `rip` was `0x7ff6b78414ba` and is now `0x7ff6b78414c0`. The instruction is 6 bytes long (`8b 15 6f 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b784302f` (`Numbers+8`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 27 of 294, line 107: `mov r8d, [Numbers+List.places]`

*load the places*

```text
(gdb) x/i $rip
=> 0x7ff6b78414c0 <main.main_Next+21>:    mov    r8d,DWORD PTR [rip+0x1b6c]        # 0x7ff6b7843033 <Numbers+12>
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704              * r8  0x2                2                    * rip    0x7ff6b78414c7     <main.main_Next+28>
  rbx 0x1                1                      r9  0x640070           6553712                eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b7843033`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[Numbers+List.places]` into `r8d`. The number is `2`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[Numbers+List.places]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2`. `rip` was `0x7ff6b78414c0` and is now `0x7ff6b78414c7`. The instruction is 7 bytes long (`44 8b 05 6c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b7843033` (`Numbers+12`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 28 of 294, line 108: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6b78414c7 <main.main_Next+28>:    lea    rcx,[rip+0x1b32]        # 0x7ff6b7843000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x2                2                    * rip    0x7ff6b78414ce     <main.main_Next+35>
  rbx 0x1                1                      r9  0x640070           6553712                eflags 0x206              [ PF IF ]
* rcx 0x7ff6b7843000     140697617575936        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b7847040
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b7843000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ff6b7843027` and is now `0x7ff6b7843000`. `rip` was `0x7ff6b78414c7` and is now `0x7ff6b78414ce`. The instruction is 7 bytes long (`48 8d 0d 32 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 294, line 109: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6b78414ce <main.main_Next+35>:    call   0x7ff6b7842660 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414d3     <main.main_Next+40>
  rbx 0x1                1                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000001
0x5ffe70:    0x0000000000000002    0x0000000000640070
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x64df10` and is now `0x14`. `rcx` was `0x7ff6b7843000` and is now `0x5ffdb0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x2` and is now `0x7ffffffffffffffc`. `r9` was `0x640070` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa7f`. `r11` was `0x1` and is now `0x5ffcb0`. `rip` was `0x7ff6b78414ce` and is now `0x7ff6b78414d3`. The instruction is 5 bytes long (`e8 8d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 294, line 110: `inc ebx`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff6b78414d3 <main.main_Next+40>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414d5     <main.main_Next+42>
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000001
0x5ffe70:    0x0000000000000002    0x0000000000640070
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff6b78414d3` and is now `0x7ff6b78414d5`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 294, line 111: `cmp ebx, 10`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x7ff6b78414d5 <main.main_Next+42>:    cmp    ebx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414d8     <main.main_Next+45>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000001
0x5ffe70:    0x0000000000000002    0x0000000000640070
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number 10 (in hex `0xa`). Secretly it subtracts: 2 − 10 = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b78414d5` and is now `0x7ff6b78414d8`. The instruction is 3 bytes long (`83 fb 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 294, line 112: `jle .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6b78414d8 <main.main_Next+45>:    jle    0x7ff6b78414ab <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414ab     <main.main_Next>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000001
0x5ffe70:    0x0000000000000002    0x0000000000640070
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b78414d8` and is now `0x7ff6b78414ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 294, line 103: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6b78414ab <main.main_Next>:    lea    rcx,[rip+0x1b75]        # 0x7ff6b7843027 <Numbers>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414b2     <main.main_Next+7>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000001
0x5ffe70:    0x0000000000000002    0x0000000000640070
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b7843027` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6b7843027`. `rip` was `0x7ff6b78414ab` and is now `0x7ff6b78414b2`. The instruction is 7 bytes long (`48 8d 0d 75 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 294, line 104: `imul edx, ebx, 100`

*make a number*

```text
(gdb) x/i $rip
=> 0x7ff6b78414b2 <main.main_Next+7>:    imul   edx,ebx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414b5     <main.main_Next+10>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000001
0x5ffe70:    0x0000000000000002    0x0000000000640070
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It multiplies with a sign: 2 × 100 = 200. The result goes into `edx`.
- **Registers:**  `rdx` was `0x10000` and is now `0xc8`. `rip` was `0x7ff6b78414b2` and is now `0x7ff6b78414b5`. The instruction is 3 bytes long (`6b d3 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 294, line 105: `call Append`

*put it at the end*

```text
(gdb) x/i $rip
=> 0x7ff6b78414b5 <main.main_Next+10>:    call   0x7ff6b7841450 <Append.Append_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841450     <Append.Append_Push…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x0000000000000001    0x0000000000000002
0x5ffe78:    0x0000000000640070    0x00007ff6b7847040
0x5ffe88:    0x00007ff6b78410c9    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b78414ba`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Append`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6b78414b5` and is now `0x7ff6b7841450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `ba 14 84 b7 f6 7f 00 00`. As a number that is `0x7ff6b78414ba`.

#### Step 36 of 294, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841450 <Append.Append_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841451     <Append.Append_Push…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000002    0x00007ff6b78414ba
0x5ffe60:    0x00007ff6b7847040    0x0000000000000001
0x5ffe70:    0x0000000000000002    0x0000000000640070
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff6b7841450` and is now `0x7ff6b7841451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 37 of 294, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841451 <Append.Append_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841453     <Append.Append_Push…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000002
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x0000000000000001    0x0000000000000002
0x5ffe78:    0x0000000000640070    0x00007ff6b7847040
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6b7841451` and is now `0x7ff6b7841453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 38 of 294, line 62: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841453 <Append.Append_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841457     <Append.Append_Push…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff6b7841453` and is now `0x7ff6b7841457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 39 of 294, line 63: `mov rbx, rcx`

*keep address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6b7841457 <Append.Append_Push_Registers+7>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784145a     <Append.Append_Push…
* rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is `0x7ff6b7843027`. Before, `rbx` held `2`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x2` and is now `0x7ff6b7843027`. `rip` was `0x7ff6b7841457` and is now `0x7ff6b784145a`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 294, line 64: `mov r12d, edx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff6b784145a <Append.Append_Push_Registers+10>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784145d     <Append.Append_Push…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                    * r12 0xc8               200                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is 200 (in hex `0xc8`). Before, `r12d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0xc8`. `rip` was `0x7ff6b784145a` and is now `0x7ff6b784145d`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 294, line 65: `mov eax, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6b784145d <Append.Append_Push_Registers+13>:    mov    eax,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841460     <Append.Append_Push…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x01    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0x8` and gets `0x7ff6b784302f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `eax`. The number is `1`. Before, `eax` held 20 (in hex `0x14`). That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x14` and is now `0x1`. `rip` was `0x7ff6b784145d` and is now `0x7ff6b7841460`. The instruction is 3 bytes long (`8b 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b784302f` (`Numbers+8`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 42 of 294, line 66: `cmp eax, [rbx+List.places]`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x7ff6b7841460 <Append.Append_Push_Registers+16>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841463     <Append.Append_Push…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0xc` and gets `0x7ff6b7843033`. That is the place that we call `Numbers+12`. `cmp` compares `eax`, which holds `1`, with the memory at `[rbx+List.places]`, which holds `2`. Secretly it subtracts: 1 − 2 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b7841460` and is now `0x7ff6b7841463`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b7843033` (`Numbers+12`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 43 of 294, line 67: `jl .Append_Store`

*no, there is a free place*

```text
(gdb) x/i $rip
=> 0x7ff6b7841463 <Append.Append_Push_Registers+19>:    jl     0x7ff6b784147a <Append.Append_Store>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784147a     <Append.Append_Stor…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Append_Store`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6b7841463` and is now `0x7ff6b784147a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 294, line 76: `mov rax, [rbx+List.numbers]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x7ff6b784147a <Append.Append_Store>:    mov    rax,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff6b7843027
0x7ff6b7843027 <Numbers>:    0x10    0xdf    0x64    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784147d     <Append.Append_Stor…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6b78414ba
(gdb) x/8xb 0x7ff6b7843027
0x7ff6b7843027 <Numbers>:    0x10    0xdf    0x64    0x00    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. That is the address: `0x7ff6b7843027`. That is the place that we call `Numbers`. It copies 8 bytes from the memory at `[rbx+List.numbers]` into `rax`. The number is 6610704 (in hex `0x64df10`). Before, `rax` held `1`. That old number is gone now. The memory at `[rbx+List.numbers]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x1` and is now `0x64df10`. `rip` was `0x7ff6b784147a` and is now `0x7ff6b784147d`. The instruction is 3 bytes long (`48 8b 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b7843027` (`Numbers`): `10 df 64 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6610704 (in hex `0x64df10`).

#### Step 45 of 294, line 77: `mov r10d, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6b784147d <Append.Append_Store+3>:    mov    r10d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841481     <Append.Append_Stor…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6b7843027     140697617575975      * r10 0x1                1                      cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x01    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0x8` and gets `0x7ff6b784302f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `r10d`. The number is `1`. Before, `r10d` held `0x5ffa7f`. That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x5ffa7f` and is now `0x1`. `rip` was `0x7ff6b784147d` and is now `0x7ff6b7841481`. The instruction is 4 bytes long (`44 8b 53 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b784302f` (`Numbers+8`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 46 of 294, line 78: `mov [rax+r10*4], r12d`

*store the number*

```text
(gdb) x/i $rip
=> 0x7ff6b7841481 <Append.Append_Store+7>:    mov    DWORD PTR [rax+r10*4],r12d
(gdb) x/4xb 0x64df14
0x64df14:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841485     <Append.Append_Stor…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6b78414ba
(gdb) x/4xb 0x64df14
0x64df14:    0xc8    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x01
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 6610704 (in hex `0x64df10`) and `r10` holds `1`. It calculates `rax+r10*4` and gets `0x64df14`. It copies 4 bytes from `r12d` into the memory at `[rax+r10*4]`. The number is 200 (in hex `0xc8`). Before, the memory at `[rax+r10*4]` held `0xbaadf00d`. That old number is gone now. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b7841481` and is now `0x7ff6b7841485`. The instruction is 4 bytes long (`46 89 24 90`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x64df14` were `0d f0 ad ba` and are now `c8 00 00 00`. The lowest byte stands first. As a number that is 200 (in hex `0xc8`).

#### Step 47 of 294, line 79: `inc dword [rbx+List.count]`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff6b7841485 <Append.Append_Store+11>:    inc    DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841488     <Append.Append_Pop_…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                 * eflags 0x203              [ CF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0x8` and gets `0x7ff6b784302f`. That is the place that we call `Numbers+8`. The memory at `[rbx+List.count]` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rip` was `0x7ff6b7841485` and is now `0x7ff6b7841488`. The instruction is 3 bytes long (`ff 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `inc` never touches it. Now: `CF=1` **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6b784302f` (`Numbers+8`) were `01 00 00 00` and are now `02 00 00 00`. The lowest byte stands first. As a number that is `2`.

#### Step 48 of 294, line 81: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841488 <Append.Append_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784148c     <Append.Append_Pop_…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000002
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x0000000000000001    0x0000000000000002
0x5ffe78:    0x0000000000640070    0x00007ff6b7847040
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff6b7841488` and is now `0x7ff6b784148c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 49 of 294, line 82: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b784148c <Append.Append_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784148e     <Append.Append_Pop_…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000002    0x00007ff6b78414ba
0x5ffe60:    0x00007ff6b7847040    0x0000000000000001
0x5ffe70:    0x0000000000000002    0x0000000000640070
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0xc8` and is now `0x1`. `rip` was `0x7ff6b784148c` and is now `0x7ff6b784148e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 50 of 294, line 83: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b784148e <Append.Append_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784148f     <Append.Append_Pop_…
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x0000000000000001    0x0000000000000002
0x5ffe78:    0x0000000000640070    0x00007ff6b7847040
0x5ffe88:    0x00007ff6b78410c9    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `2`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x7ff6b7843027` and is now `0x2`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6b784148e` and is now `0x7ff6b784148f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 51 of 294, line 84: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b784148f <Append.Append_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414ba     <main.main_Next+15>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000001
0x5ffe70:    0x0000000000000002    0x0000000000640070
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b78414ba`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6b784148f` and is now `0x7ff6b78414ba`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `ba 14 84 b7 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 294, line 106: `mov edx, [Numbers+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6b78414ba <main.main_Next+15>:    mov    edx,DWORD PTR [rip+0x1b6f]        # 0x7ff6b784302f <Numbers+8>
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414c0     <main.main_Next+21>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
* rdx 0x2                2                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000001
0x5ffe70:    0x0000000000000002    0x0000000000640070
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b784302f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[Numbers+List.count]` into `edx`. The number is `2`. Before, `edx` held 200 (in hex `0xc8`). That old number is gone now. The memory at `[Numbers+List.count]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xc8` and is now `0x2`. `rip` was `0x7ff6b78414ba` and is now `0x7ff6b78414c0`. The instruction is 6 bytes long (`8b 15 6f 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b784302f` (`Numbers+8`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 53 of 294, line 107: `mov r8d, [Numbers+List.places]`

*load the places*

```text
(gdb) x/i $rip
=> 0x7ff6b78414c0 <main.main_Next+21>:    mov    r8d,DWORD PTR [rip+0x1b6c]        # 0x7ff6b7843033 <Numbers+12>
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704              * r8  0x2                2                    * rip    0x7ff6b78414c7     <main.main_Next+28>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x1                1                      cs     0x33               51
  rdx 0x2                2                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000001
0x5ffe70:    0x0000000000000002    0x0000000000640070
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b7843033`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[Numbers+List.places]` into `r8d`. The number is `2`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[Numbers+List.places]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2`. `rip` was `0x7ff6b78414c0` and is now `0x7ff6b78414c7`. The instruction is 7 bytes long (`44 8b 05 6c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b7843033` (`Numbers+12`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 54 of 294, line 108: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6b78414c7 <main.main_Next+28>:    lea    rcx,[rip+0x1b32]        # 0x7ff6b7843000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x2                2                    * rip    0x7ff6b78414ce     <main.main_Next+35>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff6b7843000     140697617575936        r10 0x1                1                      cs     0x33               51
  rdx 0x2                2                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000001
0x5ffe70:    0x0000000000000002    0x0000000000640070
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b7843000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ff6b7843027` and is now `0x7ff6b7843000`. `rip` was `0x7ff6b78414c7` and is now `0x7ff6b78414ce`. The instruction is 7 bytes long (`48 8d 0d 32 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 294, line 109: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6b78414ce <main.main_Next+35>:    call   0x7ff6b7842660 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414d3     <main.main_Next+40>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x64df10` and is now `0x14`. `rcx` was `0x7ff6b7843000` and is now `0x5ffdb0`. `rdx` was `0x2` and is now `0x10000`. `r8` was `0x2` and is now `0x7ffffffffffffffc`. `r10` was `0x1` and is now `0x5ffa7f`. `rip` was `0x7ff6b78414ce` and is now `0x7ff6b78414d3`. The instruction is 5 bytes long (`e8 8d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 294, line 110: `inc ebx`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff6b78414d3 <main.main_Next+40>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414d5     <main.main_Next+42>
* rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x7ff6b78414d3` and is now `0x7ff6b78414d5`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 294, line 111: `cmp ebx, 10`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x7ff6b78414d5 <main.main_Next+42>:    cmp    ebx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414d8     <main.main_Next+45>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number 10 (in hex `0xa`). Secretly it subtracts: 3 − 10 = -7. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b78414d5` and is now `0x7ff6b78414d8`. The instruction is 3 bytes long (`83 fb 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 294, line 112: `jle .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6b78414d8 <main.main_Next+45>:    jle    0x7ff6b78414ab <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414ab     <main.main_Next>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b78414d8` and is now `0x7ff6b78414ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 294, line 103: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6b78414ab <main.main_Next>:    lea    rcx,[rip+0x1b75]        # 0x7ff6b7843027 <Numbers>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414b2     <main.main_Next+7>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b7843027` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6b7843027`. `rip` was `0x7ff6b78414ab` and is now `0x7ff6b78414b2`. The instruction is 7 bytes long (`48 8d 0d 75 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 294, line 104: `imul edx, ebx, 100`

*make a number*

```text
(gdb) x/i $rip
=> 0x7ff6b78414b2 <main.main_Next+7>:    imul   edx,ebx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414b5     <main.main_Next+10>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x12c              300                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It multiplies with a sign: 3 × 100 = 300. The result goes into `edx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x12c`. `rip` was `0x7ff6b78414b2` and is now `0x7ff6b78414b5`. The instruction is 3 bytes long (`6b d3 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 294, line 105: `call Append`

*put it at the end*

```text
(gdb) x/i $rip
=> 0x7ff6b78414b5 <main.main_Next+10>:    call   0x7ff6b7841450 <Append.Append_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841450     <Append.Append_Push…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x0000000000000002    0x0000000000000002
0x5ffe78:    0x0000000000002042    0x00007ff6b7847040
0x5ffe88:    0x00007ff6b78410c9    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b78414ba`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Append`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6b78414b5` and is now `0x7ff6b7841450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `ba 14 84 b7 f6 7f 00 00`. As a number that is `0x7ff6b78414ba`.

#### Step 62 of 294, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841450 <Append.Append_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841451     <Append.Append_Push…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
0x5ffe60:    0x00007ff6b7847040    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `3` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff6b7841450` and is now `0x7ff6b7841451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `03 00 00 00 00 00 00 00`. As a number that is `3`.

#### Step 63 of 294, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841451 <Append.Append_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841453     <Append.Append_Push…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000003
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x0000000000000002    0x0000000000000002
0x5ffe78:    0x0000000000002042    0x00007ff6b7847040
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6b7841451` and is now `0x7ff6b7841453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 64 of 294, line 62: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841453 <Append.Append_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841457     <Append.Append_Push…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff6b7841453` and is now `0x7ff6b7841457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 65 of 294, line 63: `mov rbx, rcx`

*keep address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6b7841457 <Append.Append_Push_Registers+7>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784145a     <Append.Append_Push…
* rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is `0x7ff6b7843027`. Before, `rbx` held `3`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x3` and is now `0x7ff6b7843027`. `rip` was `0x7ff6b7841457` and is now `0x7ff6b784145a`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 294, line 64: `mov r12d, edx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff6b784145a <Append.Append_Push_Registers+10>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784145d     <Append.Append_Push…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                    * r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is 300 (in hex `0x12c`). Before, `r12d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x12c`. `rip` was `0x7ff6b784145a` and is now `0x7ff6b784145d`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 294, line 65: `mov eax, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6b784145d <Append.Append_Push_Registers+13>:    mov    eax,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841460     <Append.Append_Push…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0x8` and gets `0x7ff6b784302f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `eax`. The number is `2`. Before, `eax` held 20 (in hex `0x14`). That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x14` and is now `0x2`. `rip` was `0x7ff6b784145d` and is now `0x7ff6b7841460`. The instruction is 3 bytes long (`8b 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b784302f` (`Numbers+8`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 68 of 294, line 66: `cmp eax, [rbx+List.places]`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x7ff6b7841460 <Append.Append_Push_Registers+16>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841463     <Append.Append_Push…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0xc` and gets `0x7ff6b7843033`. That is the place that we call `Numbers+12`. `cmp` compares `eax`, which holds `2`, with the memory at `[rbx+List.places]`, which holds `2`. Secretly it subtracts: 2 − 2 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b7841460` and is now `0x7ff6b7841463`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b7843033` (`Numbers+12`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 69 of 294, line 67: `jl .Append_Store`

*no, there is a free place*

```text
(gdb) x/i $rip
=> 0x7ff6b7841463 <Append.Append_Push_Registers+19>:    jl     0x7ff6b784147a <Append.Append_Store>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841465     <Append.Append_Grow>
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6b7841463` and is now `0x7ff6b7841465`. The instruction is 2 bytes long (`7c 15`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 294, line 69: `shl dword [rbx+List.places], 1`

*twice as many places*

```text
(gdb) x/i $rip
=> 0x7ff6b7841465 <Append.Append_Grow>:    shl    DWORD PTR [rbx+0xc],1
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841468     <Append.Append_Grow…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x04    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0xc` and gets `0x7ff6b7843033`. That is the place that we call `Numbers+12`. It moves all bits of the memory at `[rbx+List.places]` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0010 before = 20000 0000 0000 0000 0000 0000 0000 0100 after = 4`
- **Registers:**  `rip` was `0x7ff6b7841465` and is now `0x7ff6b7841468`. The instruction is 3 bytes long (`d1 63 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6b7843033` (`Numbers+12`) were `02 00 00 00` and are now `04 00 00 00`. The lowest byte stands first. As a number that is `4`.

#### Step 71 of 294, line 70: `mov rcx, [rbx+List.numbers]`

*load the old room*

```text
(gdb) x/i $rip
=> 0x7ff6b7841468 <Append.Append_Grow+3>:    mov    rcx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff6b7843027
0x7ff6b7843027 <Numbers>:    0x10    0xdf    0x64    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784146b     <Append.Append_Grow…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x64df10           6610704                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/8xb 0x7ff6b7843027
0x7ff6b7843027 <Numbers>:    0x10    0xdf    0x64    0x00    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. That is the address: `0x7ff6b7843027`. That is the place that we call `Numbers`. It copies 8 bytes from the memory at `[rbx+List.numbers]` into `rcx`. The number is 6610704 (in hex `0x64df10`). Before, `rcx` held `0x7ff6b7843027`. That old number is gone now. The memory at `[rbx+List.numbers]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ff6b7843027` and is now `0x64df10`. `rip` was `0x7ff6b7841468` and is now `0x7ff6b784146b`. The instruction is 3 bytes long (`48 8b 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b7843027` (`Numbers`): `10 df 64 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6610704 (in hex `0x64df10`).

#### Step 72 of 294, line 71: `mov edx, [rbx+List.places]`

*load the places*

```text
(gdb) x/i $rip
=> 0x7ff6b784146b <Append.Append_Grow+6>:    mov    edx,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784146e     <Append.Append_Grow…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64df10           6610704                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x4                4                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x04    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0xc` and gets `0x7ff6b7843033`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rbx+List.places]` into `edx`. The number is `4`. Before, `edx` held 300 (in hex `0x12c`). That old number is gone now. The memory at `[rbx+List.places]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x12c` and is now `0x4`. `rip` was `0x7ff6b784146b` and is now `0x7ff6b784146e`. The instruction is 3 bytes long (`8b 53 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b7843033` (`Numbers+12`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

#### Step 73 of 294, line 72: `shl rdx, 2`

*4 bytes for each place*

```text
(gdb) x/i $rip
=> 0x7ff6b784146e <Append.Append_Grow+9>:    shl    rdx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841472     <Append.Append_Grow…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64df10           6610704                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10               16                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It moves all bits of `rdx` 2 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0100 before = 40000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0001 0000 after = 16`
- **Registers:**  `rdx` was `0x4` and is now `0x10`. `rip` was `0x7ff6b784146e` and is now `0x7ff6b7841472`. The instruction is 4 bytes long (`48 c1 e2 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 294, line 73: `call realloc`

*ask for a larger room*

```text
(gdb) x/i $rip
=> 0x7ff6b7841472 <Append.Append_Grow+13>:    call   0x7ff6b78428b0 <realloc>
(gdb) nexti
(gdb) info registers
* rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841477     <Append.Append_Grow…
  rbx 0x7ff6b7843027     140697617575975      * r9  0x64df0f           6610703                eflags 0x202              [ IF ]
* rcx 0x8fdf3f9717810000 -8079669288312438784 * r10 0x64df0            413168                 cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff6b7843027    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `realloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 6610704 (in hex `0x64df10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2` and is now `0x64df10`. `rcx` was `0x64df10` and is now `0x8fdf3f9717810000`. `rdx` was `0x10` and is now `0x10000`. `r9` was `0x2042` and is now `0x64df0f`. `r10` was `0x5ffa7f` and is now `0x64df0`. `r11` was `0x5ffcb0` and is now `0x5ffa70`. `rip` was `0x7ff6b7841472` and is now `0x7ff6b7841477`. The instruction is 5 bytes long (`e8 39 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 294, line 74: `mov [rbx+List.numbers], rax`

*keep the new address*

```text
(gdb) x/i $rip
=> 0x7ff6b7841477 <Append.Append_Grow+18>:    mov    QWORD PTR [rbx],rax
(gdb) x/8xb 0x7ff6b7843027
0x7ff6b7843027 <Numbers>:    0x10    0xdf    0x64    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784147a     <Append.Append_Stor…
  rbx 0x7ff6b7843027     140697617575975        r9  0x64df0f           6610703                eflags 0x202              [ IF ]
  rcx 0x8fdf3f9717810000 -8079669288312438784   r10 0x64df0            413168                 cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff6b7843027    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/8xb 0x7ff6b7843027
0x7ff6b7843027 <Numbers>:    0x10    0xdf    0x64    0x00    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. That is the address: `0x7ff6b7843027`. That is the place that we call `Numbers`. It copies 8 bytes from `rax` into the memory at `[rbx+List.numbers]`. The number is 6610704 (in hex `0x64df10`). The same number was already there, so nothing looks different, but the copy did happen. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b7841477` and is now `0x7ff6b784147a`. The instruction is 3 bytes long (`48 89 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6b7843027` (`Numbers`): `10 df 64 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 76 of 294, line 76: `mov rax, [rbx+List.numbers]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x7ff6b784147a <Append.Append_Store>:    mov    rax,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff6b7843027
0x7ff6b7843027 <Numbers>:    0x10    0xdf    0x64    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784147d     <Append.Append_Stor…
  rbx 0x7ff6b7843027     140697617575975        r9  0x64df0f           6610703                eflags 0x202              [ IF ]
  rcx 0x8fdf3f9717810000 -8079669288312438784   r10 0x64df0            413168                 cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff6b7843027    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/8xb 0x7ff6b7843027
0x7ff6b7843027 <Numbers>:    0x10    0xdf    0x64    0x00    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. That is the address: `0x7ff6b7843027`. That is the place that we call `Numbers`. It copies 8 bytes from the memory at `[rbx+List.numbers]` into `rax`. The number is 6610704 (in hex `0x64df10`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+List.numbers]` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b784147a` and is now `0x7ff6b784147d`. The instruction is 3 bytes long (`48 8b 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b7843027` (`Numbers`): `10 df 64 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6610704 (in hex `0x64df10`).

#### Step 77 of 294, line 77: `mov r10d, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6b784147d <Append.Append_Store+3>:    mov    r10d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841481     <Append.Append_Stor…
  rbx 0x7ff6b7843027     140697617575975        r9  0x64df0f           6610703                eflags 0x202              [ IF ]
  rcx 0x8fdf3f9717810000 -8079669288312438784 * r10 0x2                2                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff6b7843027    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0x8` and gets `0x7ff6b784302f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `r10d`. The number is `2`. Before, `r10d` held `0x64df0`. That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x64df0` and is now `0x2`. `rip` was `0x7ff6b784147d` and is now `0x7ff6b7841481`. The instruction is 4 bytes long (`44 8b 53 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b784302f` (`Numbers+8`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 78 of 294, line 78: `mov [rax+r10*4], r12d`

*store the number*

```text
(gdb) x/i $rip
=> 0x7ff6b7841481 <Append.Append_Store+7>:    mov    DWORD PTR [rax+r10*4],r12d
(gdb) x/4xb 0x64df18
0x64df18:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841485     <Append.Append_Stor…
  rbx 0x7ff6b7843027     140697617575975        r9  0x64df0f           6610703                eflags 0x202              [ IF ]
  rcx 0x8fdf3f9717810000 -8079669288312438784   r10 0x2                2                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff6b7843027    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/4xb 0x64df18
0x64df18:    0x2c    0x01    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x02
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 6610704 (in hex `0x64df10`) and `r10` holds `2`. It calculates `rax+r10*4` and gets `0x64df18`. It copies 4 bytes from `r12d` into the memory at `[rax+r10*4]`. The number is 300 (in hex `0x12c`). Before, the memory at `[rax+r10*4]` held `0xbaadf00d`. That old number is gone now. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b7841481` and is now `0x7ff6b7841485`. The instruction is 4 bytes long (`46 89 24 90`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x64df18` were `0d f0 ad ba` and are now `2c 01 00 00`. The lowest byte stands first. As a number that is 300 (in hex `0x12c`).

#### Step 79 of 294, line 79: `inc dword [rbx+List.count]`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff6b7841485 <Append.Append_Store+11>:    inc    DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841488     <Append.Append_Pop_…
  rbx 0x7ff6b7843027     140697617575975        r9  0x64df0f           6610703              * eflags 0x206              [ PF IF ]
  rcx 0x8fdf3f9717810000 -8079669288312438784   r10 0x2                2                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff6b7843027    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x03    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0x8` and gets `0x7ff6b784302f`. That is the place that we call `Numbers+8`. The memory at `[rbx+List.count]` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rip` was `0x7ff6b7841485` and is now `0x7ff6b7841488`. The instruction is 3 bytes long (`ff 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6b784302f` (`Numbers+8`) were `02 00 00 00` and are now `03 00 00 00`. The lowest byte stands first. As a number that is `3`.

#### Step 80 of 294, line 81: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841488 <Append.Append_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784148c     <Append.Append_Pop_…
  rbx 0x7ff6b7843027     140697617575975        r9  0x64df0f           6610703                eflags 0x206              [ PF IF ]
  rcx 0x8fdf3f9717810000 -8079669288312438784   r10 0x2                2                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                      r12 0x12c              300                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000003
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x0000000000000002    0x0000000000000002
0x5ffe78:    0x0000000000002042    0x00007ff6b7847040
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff6b7841488` and is now `0x7ff6b784148c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 81 of 294, line 82: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b784148c <Append.Append_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784148e     <Append.Append_Pop_…
  rbx 0x7ff6b7843027     140697617575975        r9  0x64df0f           6610703                eflags 0x206              [ PF IF ]
  rcx 0x8fdf3f9717810000 -8079669288312438784   r10 0x2                2                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000003    0x00007ff6b78414ba
0x5ffe60:    0x00007ff6b7847040    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x12c` and is now `0x1`. `rip` was `0x7ff6b784148c` and is now `0x7ff6b784148e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 82 of 294, line 83: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b784148e <Append.Append_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784148f     <Append.Append_Pop_…
* rbx 0x3                3                      r9  0x64df0f           6610703                eflags 0x206              [ PF IF ]
  rcx 0x8fdf3f9717810000 -8079669288312438784   r10 0x2                2                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x0000000000000002    0x0000000000000002
0x5ffe78:    0x0000000000002042    0x00007ff6b7847040
0x5ffe88:    0x00007ff6b78410c9    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `3`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x7ff6b7843027` and is now `0x3`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6b784148e` and is now `0x7ff6b784148f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `03 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 83 of 294, line 84: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b784148f <Append.Append_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414ba     <main.main_Next+15>
  rbx 0x3                3                      r9  0x64df0f           6610703                eflags 0x206              [ PF IF ]
  rcx 0x8fdf3f9717810000 -8079669288312438784   r10 0x2                2                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b78414ba`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6b784148f` and is now `0x7ff6b78414ba`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `ba 14 84 b7 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 84 of 294, line 106: `mov edx, [Numbers+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6b78414ba <main.main_Next+15>:    mov    edx,DWORD PTR [rip+0x1b6f]        # 0x7ff6b784302f <Numbers+8>
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414c0     <main.main_Next+21>
  rbx 0x3                3                      r9  0x64df0f           6610703                eflags 0x206              [ PF IF ]
  rcx 0x8fdf3f9717810000 -8079669288312438784   r10 0x2                2                      cs     0x33               51
* rdx 0x3                3                      r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x03    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b784302f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[Numbers+List.count]` into `edx`. The number is `3`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[Numbers+List.count]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3`. `rip` was `0x7ff6b78414ba` and is now `0x7ff6b78414c0`. The instruction is 6 bytes long (`8b 15 6f 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b784302f` (`Numbers+8`): `03 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `3`.

#### Step 85 of 294, line 107: `mov r8d, [Numbers+List.places]`

*load the places*

```text
(gdb) x/i $rip
=> 0x7ff6b78414c0 <main.main_Next+21>:    mov    r8d,DWORD PTR [rip+0x1b6c]        # 0x7ff6b7843033 <Numbers+12>
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704              * r8  0x4                4                    * rip    0x7ff6b78414c7     <main.main_Next+28>
  rbx 0x3                3                      r9  0x64df0f           6610703                eflags 0x206              [ PF IF ]
  rcx 0x8fdf3f9717810000 -8079669288312438784   r10 0x2                2                      cs     0x33               51
  rdx 0x3                3                      r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x04    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b7843033`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[Numbers+List.places]` into `r8d`. The number is `4`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[Numbers+List.places]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4`. `rip` was `0x7ff6b78414c0` and is now `0x7ff6b78414c7`. The instruction is 7 bytes long (`44 8b 05 6c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b7843033` (`Numbers+12`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

#### Step 86 of 294, line 108: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6b78414c7 <main.main_Next+28>:    lea    rcx,[rip+0x1b32]        # 0x7ff6b7843000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x64df10           6610704                r8  0x4                4                    * rip    0x7ff6b78414ce     <main.main_Next+35>
  rbx 0x3                3                      r9  0x64df0f           6610703                eflags 0x206              [ PF IF ]
* rcx 0x7ff6b7843000     140697617575936        r10 0x2                2                      cs     0x33               51
  rdx 0x3                3                      r11 0x5ffa70           6290032                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b7843000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x8fdf3f9717810000` and is now `0x7ff6b7843000`. `rip` was `0x7ff6b78414c7` and is now `0x7ff6b78414ce`. The instruction is 7 bytes long (`48 8d 0d 32 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 294, line 109: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6b78414ce <main.main_Next+35>:    call   0x7ff6b7842660 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414d3     <main.main_Next+40>
  rbx 0x3                3                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000003
0x5ffe70:    0x0000000000000004    0x000000000064df0f
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x64df10` and is now `0x14`. `rcx` was `0x7ff6b7843000` and is now `0x5ffdb0`. `rdx` was `0x3` and is now `0x10000`. `r8` was `0x4` and is now `0x7ffffffffffffffc`. `r9` was `0x64df0f` and is now `0x2042`. `r10` was `0x2` and is now `0x5ffa7f`. `r11` was `0x5ffa70` and is now `0x5ffcb0`. `rip` was `0x7ff6b78414ce` and is now `0x7ff6b78414d3`. The instruction is 5 bytes long (`e8 8d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 88 of 294, line 110: `inc ebx`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff6b78414d3 <main.main_Next+40>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414d5     <main.main_Next+42>
* rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000003
0x5ffe70:    0x0000000000000004    0x000000000064df0f
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x7ff6b78414d3` and is now `0x7ff6b78414d5`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 294, line 111: `cmp ebx, 10`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x7ff6b78414d5 <main.main_Next+42>:    cmp    ebx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414d8     <main.main_Next+45>
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000003
0x5ffe70:    0x0000000000000004    0x000000000064df0f
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number 10 (in hex `0xa`). Secretly it subtracts: 4 − 10 = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b78414d5` and is now `0x7ff6b78414d8`. The instruction is 3 bytes long (`83 fb 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 294, line 112: `jle .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6b78414d8 <main.main_Next+45>:    jle    0x7ff6b78414ab <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414ab     <main.main_Next>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000003
0x5ffe70:    0x0000000000000004    0x000000000064df0f
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b78414d8` and is now `0x7ff6b78414ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 294, line 103: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6b78414ab <main.main_Next>:    lea    rcx,[rip+0x1b75]        # 0x7ff6b7843027 <Numbers>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414b2     <main.main_Next+7>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000003
0x5ffe70:    0x0000000000000004    0x000000000064df0f
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b7843027` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6b7843027`. `rip` was `0x7ff6b78414ab` and is now `0x7ff6b78414b2`. The instruction is 7 bytes long (`48 8d 0d 75 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 294, line 104: `imul edx, ebx, 100`

*make a number*

```text
(gdb) x/i $rip
=> 0x7ff6b78414b2 <main.main_Next+7>:    imul   edx,ebx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b78414b5     <main.main_Next+10>
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x190              400                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff6b7847040    0x0000000000000003
0x5ffe70:    0x0000000000000004    0x000000000064df0f
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It multiplies with a sign: 4 × 100 = 400. The result goes into `edx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x190`. `rip` was `0x7ff6b78414b2` and is now `0x7ff6b78414b5`. The instruction is 3 bytes long (`6b d3 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 294, line 105: `call Append`

*put it at the end*

```text
(gdb) x/i $rip
=> 0x7ff6b78414b5 <main.main_Next+10>:    call   0x7ff6b7841450 <Append.Append_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841450     <Append.Append_Push…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x190              400                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x0000000000000003    0x0000000000000004
0x5ffe78:    0x000000000064df0f    0x00007ff6b7847040
0x5ffe88:    0x00007ff6b78410c9    0x00007ff600000002
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b78414ba`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Append`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6b78414b5` and is now `0x7ff6b7841450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `ba 14 84 b7 f6 7f 00 00`. As a number that is `0x7ff6b78414ba`.

#### Step 94 of 294, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841450 <Append.Append_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841451     <Append.Append_Push…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x190              400                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000004    0x00007ff6b78414ba
0x5ffe60:    0x00007ff6b7847040    0x0000000000000003
0x5ffe70:    0x0000000000000004    0x000000000064df0f
0x5ffe80:    0x00007ff6b7847040    0x00007ff6b78410c9
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `4` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff6b7841450` and is now `0x7ff6b7841451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `04 00 00 00 00 00 00 00`. As a number that is `4`.

#### Step 95 of 294, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841451 <Append.Append_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841453     <Append.Append_Push…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x190              400                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000004
0x5ffe58:    0x00007ff6b78414ba    0x00007ff6b7847040
0x5ffe68:    0x0000000000000003    0x0000000000000004
0x5ffe78:    0x000000000064df0f    0x00007ff6b7847040
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6b7841451` and is now `0x7ff6b7841453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 96 of 294, line 62: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b7841453 <Append.Append_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841457     <Append.Append_Push…
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x190              400                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000003    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff6b7841453` and is now `0x7ff6b7841457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 97 of 294, line 63: `mov rbx, rcx`

*keep address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6b7841457 <Append.Append_Push_Registers+7>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784145a     <Append.Append_Push…
* rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x190              400                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000003    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is `0x7ff6b7843027`. Before, `rbx` held `4`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x4` and is now `0x7ff6b7843027`. `rip` was `0x7ff6b7841457` and is now `0x7ff6b784145a`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 294, line 64: `mov r12d, edx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff6b784145a <Append.Append_Push_Registers+10>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b784145d     <Append.Append_Push…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x190              400                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                    * r12 0x190              400                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000003    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff6b78414ba
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is 400 (in hex `0x190`). Before, `r12d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x190`. `rip` was `0x7ff6b784145a` and is now `0x7ff6b784145d`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 294, line 65: `mov eax, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff6b784145d <Append.Append_Push_Registers+13>:    mov    eax,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841460     <Append.Append_Push…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x190              400                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x190              400                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000003    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b784302f
0x7ff6b784302f <Numbers+8>:    0x03    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0x8` and gets `0x7ff6b784302f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `eax`. The number is `3`. Before, `eax` held 20 (in hex `0x14`). That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x14` and is now `0x3`. `rip` was `0x7ff6b784145d` and is now `0x7ff6b7841460`. The instruction is 3 bytes long (`8b 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b784302f` (`Numbers+8`): `03 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `3`.

#### Step 100 of 294, line 66: `cmp eax, [rbx+List.places]`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x7ff6b7841460 <Append.Append_Push_Registers+16>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b7841463     <Append.Append_Push…
  rbx 0x7ff6b7843027     140697617575975        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6b7843027     140697617575975        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x190              400                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x190              400                    ds     0x2b               43
  rdi 0x3d               61                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff6b7847048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe68    0x00007ffd15eb50d9
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000003    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff6b78414ba
(gdb) x/4xb 0x7ff6b7843033
0x7ff6b7843033 <Numbers+12>:    0x04    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6b7843000
0x7ff6b7843000 <__data_start__>:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x7ff6b7843008 <__data_start__+8>:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x7ff6b7843010 <__data_start__+16>:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x7ff6b7843018 <Text_Last+1>:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x7ff6b7843020 <Text_Last+9>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x7ff6b7843028 <Numbers+1>:    0xdf    0x64    0x00    0x00    0x00    0x00    0x00    0x03
0x7ff6b7843030 <Numbers+9>:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6b7843027`. It calculates `rbx+0xc` and gets `0x7ff6b7843033`. That is the place that we call `Numbers+12`. `cmp` compares `eax`, which holds `3`, with the memory at `[rbx+List.places]`, which holds `4`. Secretly it subtracts: 3 − 4 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b7841460` and is now `0x7ff6b7841463`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b7843033` (`Numbers+12`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

**This page shows the steps 1 to 100 of the 294 steps of `grow`.** You find all of them in the extra book [38-heap.pdf](../textbook/steps/38-heap.pdf).

---

## More Programs

The extra book [38-heap.pdf](../textbook/steps/38-heap.pdf) shows the steps of the other programs of this chapter, too: `broken` (9), `bullets` (240), `copy_text` (132), `fixed` (15), `order` (15), `table` (252).

[Back to Week 51](WEEK051.md)
