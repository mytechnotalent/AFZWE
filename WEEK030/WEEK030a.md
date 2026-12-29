# Week 30a: Every Line and Every Step in GDB

This is the second notebook of [Week 30](WEEK030.md), *Comparing and Jumping: cmp and the Conditional Jumps*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `twoways.asm`: the source code

```nasm
;
; FILE: twoways.asm
;
; DESCRIPTION:
; Compares the same bits in two ways.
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
Text_Signed:
  db        "with a sign:     %d", 10, 0                        ; line for the first answer
Text_Unsigned:
  db        "without a sign:  %d", 10, 0                        ; line for the second answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks if -1 is less than 1, with jl and with jb.
;
; @details The answer is 1 for yes and 0 for no.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, -1                                             ; load the first number
.main_Signed:
  mov       r12d, 1                                             ; expect yes
  cmp       ebx, 1                                              ; compare both numbers
  jl        .main_Show_Signed                                   ; branch if less, with a sign
  mov       r12d, 0                                             ; the answer is no
.main_Show_Signed:
  lea       rcx, [Text_Signed]                                  ; load address of the line
  mov       edx, r12d                                           ; load the answer
  call      printf                                              ; show it
.main_Unsigned:
  mov       r12d, 1                                             ; expect yes
  cmp       ebx, 1                                              ; compare both numbers
  jb        .main_Show_Unsigned                                 ; branch if below, without a sign
  mov       r12d, 0                                             ; the answer is no
.main_Show_Unsigned:
  lea       rcx, [Text_Unsigned]                                ; load address of the line
  mov       edx, r12d                                           ; load the answer
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                         | **What it does**                                             |
| -------- | -------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                    | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                  | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                    | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                  | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text_Signed:`                   | A name for the memory that follows. In the code, `Text_Signed` is the address of its first byte, and `[Text_Signed]` is what lies there. |
| 24       | `db "with a sign: %d", 10, 0`    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 25       | `Text_Unsigned:`                 | A name for the memory that follows. In the code, `Text_Unsigned` is the address of its first byte, and `[Text_Unsigned]` is what lies there. |
| 26       | `db "without a sign: %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`                  | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `main:`                          | The function `main` begins here. What it does: Asks if -1 is less than 1, with jl and with jb. |
| 43       | `.main_Push_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 44       | `push rbx`                       | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 45       | `push r12`                       | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 46       | `sub rsp, 40`                    | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `mov ebx, -1`                    | It puts the number -1 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 48       | `.main_Signed:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Signed`. |
| 49       | `mov r12d, 1`                    | It puts the number 1 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 50       | `cmp ebx, 1`                     | It compares the number in `ebx` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 51       | `jl .main_Show_Signed`           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Show_Signed`. If no, it simply goes on with the next line. |
| 52       | `mov r12d, 0`                    | It puts the number 0 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 53       | `.main_Show_Signed:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show_Signed`. |
| 54       | `lea rcx, [Text_Signed]`         | It works out the address of `Text_Signed` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `mov edx, r12d`                  | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 56       | `call printf`                    | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 57       | `.main_Unsigned:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Unsigned`. |
| 58       | `mov r12d, 1`                    | It puts the number 1 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 59       | `cmp ebx, 1`                     | It compares the number in `ebx` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 60       | `jb .main_Show_Unsigned`         | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Show_Unsigned`. If no, it simply goes on with the next line. |
| 61       | `mov r12d, 0`                    | It puts the number 0 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 62       | `.main_Show_Unsigned:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show_Unsigned`. |
| 63       | `lea rcx, [Text_Unsigned]`       | It works out the address of `Text_Unsigned` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `mov edx, r12d`                  | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 65       | `call printf`                    | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 66       | `.main_Pop_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 67       | `xor eax, eax`                   | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 68       | `add rsp, 40`                    | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 69       | `pop r12`                        | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 70       | `pop rbx`                        | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 71       | `ret`                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `twoways` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK030
PS> nasm -f win64 twoways.asm
PS> gcc twoways.obj -o twoways.exe
PS> gdb -q .\twoways.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6bce41450 in main ()
(gdb) x/i $rip
=> 0x7ff6bce41450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 30 twoways
```

#### Step 1 of 24, line 44: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bce41450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bce47170     140697707770224        r8  0x63bc00           6536192              * rip    0x7ff6bce41451     <main+1>
  rbx 0x7ff6bce47040     140697707769920        r9  0x63bab8           6535864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc38968a0491      13437183329425         cs     0x33               51
  rdx 0x6387b0           6522800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6bce414b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6bce47040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6bce41450` and is now `0x7ff6bce41451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 e4 bc f6 7f 00 00`. As a number that is `0x7ff6bce47040`.

#### Step 2 of 24, line 45: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bce41451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bce47170     140697707770224        r8  0x63bc00           6536192              * rip    0x7ff6bce41453     <main+3>
  rbx 0x7ff6bce47040     140697707769920        r9  0x63bab8           6535864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc38968a0491      13437183329425         cs     0x33               51
  rdx 0x6387b0           6522800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6bce47040
0x5ffe88:    0x00007ff6bce410c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6bce414b0    0x00000000005ffedc
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff6bce41451` and is now `0x7ff6bce41453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 24, line 46: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bce41453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bce47170     140697707770224        r8  0x63bc00           6536192              * rip    0x7ff6bce41457     <main+7>
  rbx 0x7ff6bce47040     140697707769920        r9  0x63bab8           6535864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc38968a0491      13437183329425         cs     0x33               51
  rdx 0x6387b0           6522800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff6bce41453` and is now `0x7ff6bce41457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 24, line 47: `mov ebx, -1`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff6bce41457 <main+7>:    mov    ebx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bce47170     140697707770224        r8  0x63bc00           6536192              * rip    0x7ff6bce4145c     <main.main_Signed>
* rbx 0xffffffff         4294967295             r9  0x63bab8           6535864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc38968a0491      13437183329425         cs     0x33               51
  rdx 0x6387b0           6522800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `ebx`. That fills 4 bytes. Before, `ebx` held `0xbce47040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff6bce47040` and is now `0xffffffff`. `rip` was `0x7ff6bce41457` and is now `0x7ff6bce4145c`. The instruction is 5 bytes long (`bb ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 24, line 49: `mov r12d, 1`

*expect yes*

```text
(gdb) x/i $rip
=> 0x7ff6bce4145c <main.main_Signed>:    mov    r12d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bce47170     140697707770224        r8  0x63bc00           6536192              * rip    0x7ff6bce41462     <main.main_Signed+6>
  rbx 0xffffffff         4294967295             r9  0x63bab8           6535864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc38968a0491      13437183329425         cs     0x33               51
  rdx 0x6387b0           6522800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It puts the number `1` into `r12d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6bce4145c` and is now `0x7ff6bce41462`. The instruction is 6 bytes long (`41 bc 01 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 24, line 50: `cmp ebx, 1`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x7ff6bce41462 <main.main_Signed+6>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bce47170     140697707770224        r8  0x63bc00           6536192              * rip    0x7ff6bce41465     <main.main_Signed+9>
  rbx 0xffffffff         4294967295             r9  0x63bab8           6535864              * eflags 0x282              [ SF IF ]
  rcx 0x1                1                      r10 0xc38968a0491      13437183329425         cs     0x33               51
  rdx 0x6387b0           6522800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `0xffffffff` (with a sign that is -1), with the number `1`. Secretly it subtracts: -1 − 1 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bce41462` and is now `0x7ff6bce41465`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 24, line 51: `jl .main_Show_Signed`

*branch if less, with a sign*

```text
(gdb) x/i $rip
=> 0x7ff6bce41465 <main.main_Signed+9>:    jl     0x7ff6bce4146d <main.main_Show_Signed>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bce47170     140697707770224        r8  0x63bc00           6536192              * rip    0x7ff6bce4146d     <main.main_Show_Sig…
  rbx 0xffffffff         4294967295             r9  0x63bab8           6535864                eflags 0x282              [ SF IF ]
  rcx 0x1                1                      r10 0xc38968a0491      13437183329425         cs     0x33               51
  rdx 0x6387b0           6522800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Show_Signed`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6bce41465` and is now `0x7ff6bce4146d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 24, line 54: `lea rcx, [Text_Signed]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bce4146d <main.main_Show_Signed>:    lea    rcx,[rip+0x1b8c]        # 0x7ff6bce43000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bce47170     140697707770224        r8  0x63bc00           6536192              * rip    0x7ff6bce41474     <main.main_Show_Sig…
  rbx 0xffffffff         4294967295             r9  0x63bab8           6535864                eflags 0x282              [ SF IF ]
* rcx 0x7ff6bce43000     140697707753472        r10 0xc38968a0491      13437183329425         cs     0x33               51
  rdx 0x6387b0           6522800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bce43000` goes into `rcx`. This is the address of `Text_Signed`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6bce43000`. `rip` was `0x7ff6bce4146d` and is now `0x7ff6bce41474`. The instruction is 7 bytes long (`48 8d 0d 8c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 24, line 55: `mov edx, r12d`

*load the answer*

```text
(gdb) x/i $rip
=> 0x7ff6bce41474 <main.main_Show_Signed+7>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bce47170     140697707770224        r8  0x63bc00           6536192              * rip    0x7ff6bce41477     <main.main_Show_Sig…
  rbx 0xffffffff         4294967295             r9  0x63bab8           6535864                eflags 0x282              [ SF IF ]
  rcx 0x7ff6bce43000     140697707753472        r10 0xc38968a0491      13437183329425         cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `1`. Before, `edx` held `0x6387b0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6387b0` and is now `0x1`. `rip` was `0x7ff6bce41474` and is now `0x7ff6bce41477`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 24, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bce41477 <main.main_Show_Signed+10>:    call   0x7ff6bce42600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce4147c     <main.main_Unsigned>
  rbx 0xffffffff         4294967295           * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x000000000063bc00    0x000000000063bab8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6bce47170` and is now `0x13`. `rcx` was `0x7ff6bce43000` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x63bc00` and is now `0x7ffffffffffffffc`. `r9` was `0x63bab8` and is now `0x2042`. `r10` was `0xc38968a0491` and is now `0x5ffa6f`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff6bce41477` and is now `0x7ff6bce4147c`. The instruction is 5 bytes long (`e8 84 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 24, line 58: `mov r12d, 1`

*expect yes*

```text
(gdb) x/i $rip
=> 0x7ff6bce4147c <main.main_Unsigned>:    mov    r12d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce41482     <main.main_Unsigned…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x000000000063bc00    0x000000000063bab8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It puts the number `1` into `r12d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6bce4147c` and is now `0x7ff6bce41482`. The instruction is 6 bytes long (`41 bc 01 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 24, line 59: `cmp ebx, 1`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x7ff6bce41482 <main.main_Unsigned+6>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce41485     <main.main_Unsigned…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                 * eflags 0x282              [ SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x000000000063bc00    0x000000000063bab8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `0xffffffff` (with a sign that is -1), with the number `1`. Secretly it subtracts: -1 − 1 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bce41482` and is now `0x7ff6bce41485`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 24, line 60: `jb .main_Show_Unsigned`

*branch if below, without a sign*

```text
(gdb) x/i $rip
=> 0x7ff6bce41485 <main.main_Unsigned+9>:    jb     0x7ff6bce4148d <main.main_Show_Unsigned>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce41487     <main.main_Unsigned…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                   eflags 0x282              [ SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x000000000063bc00    0x000000000063bab8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6bce41485` and is now `0x7ff6bce41487`. The instruction is 2 bytes long (`72 06`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 24, line 61: `mov r12d, 0`

*the answer is no*

```text
(gdb) x/i $rip
=> 0x7ff6bce41487 <main.main_Unsigned+11>:    mov    r12d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce4148d     <main.main_Show_Uns…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                   eflags 0x282              [ SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x000000000063bc00    0x000000000063bab8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It puts the number `0` into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff6bce41487` and is now `0x7ff6bce4148d`. The instruction is 6 bytes long (`41 bc 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 24, line 63: `lea rcx, [Text_Unsigned]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bce4148d <main.main_Show_Unsigned>:    lea    rcx,[rip+0x1b81]        # 0x7ff6bce43015 <Text_Unsigned>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce41494     <main.main_Show_Uns…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                   eflags 0x282              [ SF IF ]
* rcx 0x7ff6bce43015     140697707753493        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x000000000063bc00    0x000000000063bab8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bce43015` goes into `rcx`. This is the address of `Text_Unsigned`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6bce43015`. `rip` was `0x7ff6bce4148d` and is now `0x7ff6bce41494`. The instruction is 7 bytes long (`48 8d 0d 81 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 24, line 64: `mov edx, r12d`

*load the answer*

```text
(gdb) x/i $rip
=> 0x7ff6bce41494 <main.main_Show_Unsigned+7>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce41497     <main.main_Show_Uns…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                   eflags 0x282              [ SF IF ]
  rcx 0x7ff6bce43015     140697707753493        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x000000000063bc00    0x000000000063bab8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff6bce41494` and is now `0x7ff6bce41497`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 24, line 65: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bce41497 <main.main_Show_Unsigned+10>:    call   0x7ff6bce42600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce4149c     <main.main_Pop_Regi…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6bce43015` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff6bce41497` and is now `0x7ff6bce4149c`. The instruction is 5 bytes long (`e8 64 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 24, line 67: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6bce4149c <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce4149e     <main.main_Pop_Regi…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 19 (in hex `0x13`).
- **Registers:**  `rax` was `0x13` and is now `0x0`. `rip` was `0x7ff6bce4149c` and is now `0x7ff6bce4149e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 24, line 68: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bce4149e <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce414a2     <main.main_Pop_Regi…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6bce47040
0x5ffe88:    0x00007ff6bce410c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6bce414b0    0x00000000005ffedc
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff6bce4149e` and is now `0x7ff6bce414a2`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 20 of 24, line 69: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bce414a2 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce414a4     <main.main_Pop_Regi…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6bce414b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff6bce414a2` and is now `0x7ff6bce414a4`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 21 of 24, line 70: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bce414a4 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce414a5     <main.main_Pop_Regi…
* rbx 0x7ff6bce47040     140697707769920        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6bce410c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6bce414b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6bce47040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xffffffff` and is now `0x7ff6bce47040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6bce414a4` and is now `0x7ff6bce414a5`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 e4 bc f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 22 of 24, line 71: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6bce414a5 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bce410c9     <__tmainCRTStartup+…
  rbx 0x7ff6bce47040     140697707769920        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6387b0           6522800                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x638740           6522688                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6bce414b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6bce410c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6bce414a5` and is now `0x7ff6bce410c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 e4 bc f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `SF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+21
(gdb) continue
(gdb) set $eflags ^= 0x80
```

#### Step 23 of 24, line 51: `jl .main_Show_Signed`

*branch if less, with a sign*

```text
(gdb) x/i $rip
=> 0x7ff6bce41465 <main.main_Signed+9>:    jl     0x7ff6bce4146d <main.main_Show_Signed>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bce47170     140697707770224        r8  0x64bc00           6601728              * rip    0x7ff6bce41467     <main.main_Signed+1…
  rbx 0xffffffff         4294967295             r9  0x64bab8           6601400                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x522309cc3190     90310441709968         cs     0x33               51
  rdx 0x6487b0           6588336                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6487b0           6588336                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648740           6588224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6bce41465` and is now `0x7ff6bce41467`. The instruction is 2 bytes long (`7c 06`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 24, line 52: `mov r12d, 0`

*the answer is no*

```text
(gdb) x/i $rip
=> 0x7ff6bce41467 <main.main_Signed+11>:    mov    r12d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff6bce47170     140697707770224        r8  0x64bc00           6601728              * rip    0x7ff6bce4146d     <main.main_Show_Sig…
  rbx 0xffffffff         4294967295             r9  0x64bab8           6601400                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x522309cc3190     90310441709968         cs     0x33               51
  rdx 0x6487b0           6588336                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6487b0           6588336                es     0x2b               43
  rbp 0x7ff6bce47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648740           6588224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bce47040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6bce47040    0x00007ff6bce410c9
(gdb) x/42xb 0x7ff6bce43000
0x7ff6bce43000 <__data_start__>:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x7ff6bce43008 <__data_start__+8>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x7ff6bce43010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x7ff6bce43018 <Text_Unsigned+3>:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x7ff6bce43020 <Text_Unsigned+11>:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x7ff6bce43028 <Text_Unsigned+19>:    0x0a    0x00
```

- **What:** It puts the number `0` into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff6bce41467` and is now `0x7ff6bce4146d`. The instruction is 6 bytes long (`41 bc 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `health.asm`: the source code

```nasm
;
; FILE: health.asm
;
; DESCRIPTION:
; Chooses one of three messages.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HEALTH                        equ 25                            ; health of the player
LOW                           equ 30                            ; below this it gets dangerous

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Defeated:
  db        "You are defeated.", 10, 0                          ; line for no health
Text_Careful:
  db        "Be careful!", 10, 0                                ; line for little health
Text_Fine:
  db        "You are fine.", 10, 0                              ; line for much health

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares the health and shows one line.
;
; @details Only one of the three parts runs. All of them meet again at .main_Show.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       eax, HEALTH                                         ; load the health
.main_Ask:
  cmp       eax, 0                                              ; compare with 0
  jle       .main_Defeated                                      ; branch if nothing is left
  cmp       eax, LOW                                            ; compare with the limit
  jl        .main_Careful                                       ; branch if it is less
.main_Fine:
  lea       rcx, [Text_Fine]                                    ; load address of the good line
  jmp       .main_Show                                          ; skip the other parts
.main_Careful:
  lea       rcx, [Text_Careful]                                 ; load address of the warning
  jmp       .main_Show                                          ; skip the last part
.main_Defeated:
  lea       rcx, [Text_Defeated]                                ; load address of the bad line
.main_Show:
  call      printf                                              ; show the chosen line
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
| 18       | `HEALTH equ 25`                 | It gives a number a name: `HEALTH` means `25` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `LOW equ 30`                    | It gives a number a name: `LOW` means `30` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Text_Defeated:`                | A name for the memory that follows. In the code, `Text_Defeated` is the address of its first byte, and `[Text_Defeated]` is what lies there. |
| 27       | `db "You are defeated.", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 28       | `Text_Careful:`                 | A name for the memory that follows. In the code, `Text_Careful` is the address of its first byte, and `[Text_Careful]` is what lies there. |
| 29       | `db "Be careful!", 10, 0`       | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `Text_Fine:`                    | A name for the memory that follows. In the code, `Text_Fine` is the address of its first byte, and `[Text_Fine]` is what lies there. |
| 31       | `db "You are fine.", 10, 0`     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `main:`                         | The function `main` begins here. What it does: Compares the health and shows one line. |
| 48       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 49       | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 50       | `mov eax, HEALTH`               | It puts the number `HEALTH` (that is 25) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 51       | `.main_Ask:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Ask`. |
| 52       | `cmp eax, 0`                    | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 53       | `jle .main_Defeated`            | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Defeated`. If no, it simply goes on with the next line. |
| 54       | `cmp eax, LOW`                  | It compares the number in `eax` (4 bytes) with the number `LOW` (that is 30). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 55       | `jl .main_Careful`              | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Careful`. If no, it simply goes on with the next line. |
| 56       | `.main_Fine:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fine`. |
| 57       | `lea rcx, [Text_Fine]`          | It works out the address of `Text_Fine` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `jmp .main_Show`                | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 59       | `.main_Careful:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Careful`. |
| 60       | `lea rcx, [Text_Careful]`       | It works out the address of `Text_Careful` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `jmp .main_Show`                | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 62       | `.main_Defeated:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Defeated`. |
| 63       | `lea rcx, [Text_Defeated]`      | It works out the address of `Text_Defeated` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `.main_Show:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 65       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 66       | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 67       | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 68       | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 69       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `health` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK030
PS> nasm -f win64 health.asm
PS> gcc health.obj -o health.exe
PS> gdb -q .\health.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6d9961450 in main ()
(gdb) x/i $rip
=> 0x7ff6d9961450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 30 health
```

#### Step 1 of 17, line 49: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9961450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d9967170     140698189197680        r8  0x75bb60           7715680              * rip    0x7ff6d9961454     <main+4>
  rbx 0x7ff6d9967040     140698189197376        r9  0x75b9c8           7715272                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x226b7cd50d52     37845051182418         cs     0x33               51
  rdx 0x758770           7702384                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758770           7702384                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x758700           7702272                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff6d9961450` and is now `0x7ff6d9961454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 17, line 50: `mov eax, HEALTH`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff6d9961454 <main+4>:    mov    eax,0x19
(gdb) stepi
(gdb) info registers
* rax 0x19               25                     r8  0x75bb60           7715680              * rip    0x7ff6d9961459     <main.main_Ask>
  rbx 0x7ff6d9967040     140698189197376        r9  0x75b9c8           7715272                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x226b7cd50d52     37845051182418         cs     0x33               51
  rdx 0x758770           7702384                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758770           7702384                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x758700           7702272                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It puts the number 25 (in hex `0x19`) into `eax`. That fills 4 bytes. Before, `eax` held `0xd9967170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6d9967170` and is now `0x19`. `rip` was `0x7ff6d9961454` and is now `0x7ff6d9961459`. The instruction is 5 bytes long (`b8 19 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 17, line 52: `cmp eax, 0`

*compare with 0*

```text
(gdb) x/i $rip
=> 0x7ff6d9961459 <main.main_Ask>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x75bb60           7715680              * rip    0x7ff6d996145c     <main.main_Ask+3>
  rbx 0x7ff6d9967040     140698189197376        r9  0x75b9c8           7715272              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x226b7cd50d52     37845051182418         cs     0x33               51
  rdx 0x758770           7702384                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758770           7702384                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x758700           7702272                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 25 (in hex `0x19`), with the number `0`. Secretly it subtracts: 25 − 0 = 25. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d9961459` and is now `0x7ff6d996145c`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 17, line 53: `jle .main_Defeated`

*branch if nothing is left*

```text
(gdb) x/i $rip
=> 0x7ff6d996145c <main.main_Ask+3>:    jle    0x7ff6d9961475 <main.main_Defeated>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x75bb60           7715680              * rip    0x7ff6d996145e     <main.main_Ask+5>
  rbx 0x7ff6d9967040     140698189197376        r9  0x75b9c8           7715272                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x226b7cd50d52     37845051182418         cs     0x33               51
  rdx 0x758770           7702384                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758770           7702384                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x758700           7702272                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6d996145c` and is now `0x7ff6d996145e`. The instruction is 2 bytes long (`7e 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 17, line 54: `cmp eax, LOW`

*compare with the limit*

```text
(gdb) x/i $rip
=> 0x7ff6d996145e <main.main_Ask+5>:    cmp    eax,0x1e
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x75bb60           7715680              * rip    0x7ff6d9961461     <main.main_Ask+8>
  rbx 0x7ff6d9967040     140698189197376        r9  0x75b9c8           7715272              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x1                1                      r10 0x226b7cd50d52     37845051182418         cs     0x33               51
  rdx 0x758770           7702384                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758770           7702384                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x758700           7702272                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 25 (in hex `0x19`), with the number 30 (in hex `0x1e`). Secretly it subtracts: 25 − 30 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d996145e` and is now `0x7ff6d9961461`. The instruction is 3 bytes long (`83 f8 1e`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 17, line 55: `jl .main_Careful`

*branch if it is less*

```text
(gdb) x/i $rip
=> 0x7ff6d9961461 <main.main_Ask+8>:    jl     0x7ff6d996146c <main.main_Careful>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x75bb60           7715680              * rip    0x7ff6d996146c     <main.main_Careful>
  rbx 0x7ff6d9967040     140698189197376        r9  0x75b9c8           7715272                eflags 0x293              [ CF AF SF IF ]
  rcx 0x1                1                      r10 0x226b7cd50d52     37845051182418         cs     0x33               51
  rdx 0x758770           7702384                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758770           7702384                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x758700           7702272                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Careful`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6d9961461` and is now `0x7ff6d996146c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 17, line 60: `lea rcx, [Text_Careful]`

*load address of the warning*

```text
(gdb) x/i $rip
=> 0x7ff6d996146c <main.main_Careful>:    lea    rcx,[rip+0x1ba0]        # 0x7ff6d9963013 <Text_Careful>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x75bb60           7715680              * rip    0x7ff6d9961473     <main.main_Careful+…
  rbx 0x7ff6d9967040     140698189197376        r9  0x75b9c8           7715272                eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff6d9963013     140698189180947        r10 0x226b7cd50d52     37845051182418         cs     0x33               51
  rdx 0x758770           7702384                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758770           7702384                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x758700           7702272                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d9963013` goes into `rcx`. This is the address of `Text_Careful`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6d9963013`. `rip` was `0x7ff6d996146c` and is now `0x7ff6d9961473`. The instruction is 7 bytes long (`48 8d 0d a0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 17, line 61: `jmp .main_Show`

*skip the last part*

```text
(gdb) x/i $rip
=> 0x7ff6d9961473 <main.main_Careful+7>:    jmp    0x7ff6d996147c <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x75bb60           7715680              * rip    0x7ff6d996147c     <main.main_Show>
  rbx 0x7ff6d9967040     140698189197376        r9  0x75b9c8           7715272                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6d9963013     140698189180947        r10 0x226b7cd50d52     37845051182418         cs     0x33               51
  rdx 0x758770           7702384                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758770           7702384                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x758700           7702272                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6d9961473` and is now `0x7ff6d996147c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 17, line 65: `call printf`

*show the chosen line*

```text
(gdb) x/i $rip
=> 0x7ff6d996147c <main.main_Show>:    call   0x7ff6d99625e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9961481     <main.main_Pop_Regi…
  rbx 0x7ff6d9967040     140698189197376      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758770           7702384                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x758700           7702272                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000758770
0x5ffe70:    0x000000000075bb60    0x000000000075b9c8
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 12 (in hex `0xc`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x19` and is now `0xc`. `rcx` was `0x7ff6d9963013` and is now `0x5ffdb0`. `rdx` was `0x758770` and is now `0x10000`. `r8` was `0x75bb60` and is now `0x7ffffffffffffffc`. `r9` was `0x75b9c8` and is now `0x2042`. `r10` was `0x226b7cd50d52` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff6d996147c` and is now `0x7ff6d9961481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 9 of the 17 steps of `health`.** You find all of them in the extra book [22-jumps.pdf](../textbook/steps/22-jumps.pdf).

The other steps follow in [Week 31a](../WEEK031/WEEK031a.md).

---

## More Programs

The extra book [22-jumps.pdf](../textbook/steps/22-jumps.pdf) shows the steps of the other programs of this chapter, too: `between` (8), `broken` (6), `fall` (6), `fixed` (7), `gaps` (7), `largest` (11), `leap` (18), `order` (6), `path` (10), `screen` (10).

[Back to Week 30](WEEK030.md)
