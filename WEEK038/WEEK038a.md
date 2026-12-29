# Week 38a: Every Line and Every Step in GDB

This is the second notebook of [Week 38](WEEK038.md), *The Windows x64 Calling Convention: Parameters and Registers*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `wipe.asm`: the source code

```nasm
;
; FILE: wipe.asm
;
; DESCRIPTION:
; Shows which registers survive a call.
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
  db        "r10 holds %d, rbx holds %d", 10, 0                 ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes 0 into every register that it may change.
;
; @details It breaks no rule. Every function may do this.
;
; @param   None
; @retval  None
;
Wipe:
.Wipe_Write:
  xor       eax, eax                                            ; clear eax
  xor       ecx, ecx                                            ; clear ecx
  xor       edx, edx                                            ; clear edx
  xor       r8d, r8d                                            ; clear r8d
  xor       r9d, r9d                                            ; clear r9d
  xor       r10d, r10d                                          ; clear r10d
  xor       r11d, r11d                                          ; clear r11d
  ret                                                           ; return to caller

;
; @brief   Keeps two numbers over a call.
;
; @details Only one of them is in a safe place.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r10d, 77                                            ; keep 77 in r10d
  mov       ebx, 77                                             ; keep 77 in ebx
  call      Wipe                                                ; call any function
.main_Show:
  mov       edx, r10d                                           ; load the first number
  mov       r8d, ebx                                            ; load the second number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                 | **What it does**                                             |
| -------- | ---------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                            | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                          | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                            | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                          | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                                  | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "r10 holds %d, rbx holds %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                          | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `Wipe:`                                  | The function `Wipe` begins here. What it does: Writes 0 into every register that it may change. |
| 41       | `.Wipe_Write:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wipe_Write`. |
| 42       | `xor eax, eax`                           | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 43       | `xor ecx, ecx`                           | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 44       | `xor edx, edx`                           | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 45       | `xor r8d, r8d`                           | It compares `r8d` with itself, bit by bit. Equal bits give 0, so `r8d` becomes 0. This is the short way to write 0 into a register. Writing to `r8d` sets the upper half of `r8` to 0. ZF becomes 1. |
| 46       | `xor r9d, r9d`                           | It compares `r9d` with itself, bit by bit. Equal bits give 0, so `r9d` becomes 0. This is the short way to write 0 into a register. Writing to `r9d` sets the upper half of `r9` to 0. ZF becomes 1. |
| 47       | `xor r10d, r10d`                         | It compares `r10d` with itself, bit by bit. Equal bits give 0, so `r10d` becomes 0. This is the short way to write 0 into a register. Writing to `r10d` sets the upper half of `r10` to 0. ZF becomes 1. |
| 48       | `xor r11d, r11d`                         | It compares `r11d` with itself, bit by bit. Equal bits give 0, so `r11d` becomes 0. This is the short way to write 0 into a register. Writing to `r11d` sets the upper half of `r11` to 0. ZF becomes 1. |
| 49       | `ret`                                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 59       | `main:`                                  | The function `main` begins here. What it does: Keeps two numbers over a call. |
| 60       | `.main_Push_Registers:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 61       | `push rbx`                               | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `sub rsp, 32`                            | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 63       | `mov r10d, 77`                           | It puts the number 77 into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 64       | `mov ebx, 77`                            | It puts the number 77 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 65       | `call Wipe`                              | It calls the function `Wipe`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wipe`. When `Wipe` is done, its `ret` comes back to the next line. What `Wipe` does: Writes 0 into every register that it may change. |
| 66       | `.main_Show:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 67       | `mov edx, r10d`                          | It copies the number in `r10d` into `edx`. `r10d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 68       | `mov r8d, ebx`                           | It copies the number in `ebx` into `r8d`. `ebx` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 69       | `lea rcx, [Text]`                        | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `call printf`                            | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 71       | `.main_Pop_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 72       | `xor eax, eax`                           | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 73       | `add rsp, 32`                            | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 74       | `pop rbx`                                | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 75       | `ret`                                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `wipe` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK038
PS> nasm -f win64 wipe.asm
PS> gcc wipe.obj -o wipe.exe
PS> gdb -q .\wipe.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6c0ca1463 in main ()
(gdb) x/i $rip
=> 0x7ff6c0ca1463 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 38 wipe
```

#### Step 1 of 21, line 61: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1463 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c0ca7170     140697773175152        r8  0x7f71d0           8352208              * rip    0x7ff6c0ca1464     <main+1>
  rbx 0x7ff6c0ca7040     140697773174848        r9  0x7f36e8           8337128                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb6c98c442e47     200976757960263        cs     0x33               51
  rdx 0x7eded0           8314576                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6c0ca7040    0x00007ff6c0ca10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6c0ca14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6c0ca7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6c0ca1463` and is now `0x7ff6c0ca1464`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 ca c0 f6 7f 00 00`. As a number that is `0x7ff6c0ca7040`.

#### Step 2 of 21, line 62: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1464 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c0ca7170     140697773175152        r8  0x7f71d0           8352208              * rip    0x7ff6c0ca1468     <main+5>
  rbx 0x7ff6c0ca7040     140697773174848        r9  0x7f36e8           8337128                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb6c98c442e47     200976757960263        cs     0x33               51
  rdx 0x7eded0           8314576                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c0ca7040
0x5ffe80:    0x00007ff6c0ca7040    0x00007ff6c0ca10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff6c0ca1464` and is now `0x7ff6c0ca1468`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 21, line 63: `mov r10d, 77`

*keep 77 in r10d*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1468 <main+5>:    mov    r10d,0x4d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c0ca7170     140697773175152        r8  0x7f71d0           8352208              * rip    0x7ff6c0ca146e     <main+11>
  rbx 0x7ff6c0ca7040     140697773174848        r9  0x7f36e8           8337128                eflags 0x206              [ PF IF ]
  rcx 0x1                1                    * r10 0x4d               77                     cs     0x33               51
  rdx 0x7eded0           8314576                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c0ca7040
0x5ffe80:    0x00007ff6c0ca7040    0x00007ff6c0ca10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 77 (in hex `0x4d`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x8c442e47`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0xb6c98c442e47` and is now `0x4d`. `rip` was `0x7ff6c0ca1468` and is now `0x7ff6c0ca146e`. The instruction is 6 bytes long (`41 ba 4d 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 21, line 64: `mov ebx, 77`

*keep 77 in ebx*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca146e <main+11>:    mov    ebx,0x4d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c0ca7170     140697773175152        r8  0x7f71d0           8352208              * rip    0x7ff6c0ca1473     <main+16>
* rbx 0x4d               77                     r9  0x7f36e8           8337128                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x4d               77                     cs     0x33               51
  rdx 0x7eded0           8314576                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c0ca7040
0x5ffe80:    0x00007ff6c0ca7040    0x00007ff6c0ca10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 77 (in hex `0x4d`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0xc0ca7040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff6c0ca7040` and is now `0x4d`. `rip` was `0x7ff6c0ca146e` and is now `0x7ff6c0ca1473`. The instruction is 5 bytes long (`bb 4d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 21, line 65: `call Wipe`

*call any function*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1473 <main+16>:    call   0x7ff6c0ca1450 <Wipe.Wipe_Write>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c0ca7170     140697773175152        r8  0x7f71d0           8352208              * rip    0x7ff6c0ca1450     <Wipe.Wipe_Write>
  rbx 0x4d               77                     r9  0x7f36e8           8337128                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x4d               77                     cs     0x33               51
  rdx 0x7eded0           8314576                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6c0ca1478    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6c0ca7040    0x00007ff6c0ca7040
0x5ffe88:    0x00007ff6c0ca10c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6c0ca1478`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wipe`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6c0ca1473` and is now `0x7ff6c0ca1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `78 14 ca c0 f6 7f 00 00`. As a number that is `0x7ff6c0ca1478`.

#### Step 6 of 21, line 42: `xor eax, eax`

*clear eax*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1450 <Wipe.Wipe_Write>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7f71d0           8352208              * rip    0x7ff6c0ca1452     <Wipe.Wipe_Write+2>
  rbx 0x4d               77                     r9  0x7f36e8           8337128              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x4d               77                     cs     0x33               51
  rdx 0x7eded0           8314576                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6c0ca1478    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6c0ca7040    0x00007ff6c0ca7040
0x5ffe88:    0x00007ff6c0ca10c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xc0ca7170`.
- **Registers:**  `rax` was `0x7ff6c0ca7170` and is now `0x0`. `rip` was `0x7ff6c0ca1450` and is now `0x7ff6c0ca1452`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 21, line 43: `xor ecx, ecx`

*clear ecx*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1452 <Wipe.Wipe_Write+2>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7f71d0           8352208              * rip    0x7ff6c0ca1454     <Wipe.Wipe_Write+4>
  rbx 0x4d               77                     r9  0x7f36e8           8337128                eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x4d               77                     cs     0x33               51
  rdx 0x7eded0           8314576                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6c0ca1478    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6c0ca7040    0x00007ff6c0ca7040
0x5ffe88:    0x00007ff6c0ca10c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held `1`.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff6c0ca1452` and is now `0x7ff6c0ca1454`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 21, line 44: `xor edx, edx`

*clear edx*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1454 <Wipe.Wipe_Write+4>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7f71d0           8352208              * rip    0x7ff6c0ca1456     <Wipe.Wipe_Write+6>
  rbx 0x4d               77                     r9  0x7f36e8           8337128                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x4d               77                     cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6c0ca1478    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6c0ca7040    0x00007ff6c0ca7040
0x5ffe88:    0x00007ff6c0ca10c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 8314576 (in hex `0x7eded0`).
- **Registers:**  `rdx` was `0x7eded0` and is now `0x0`. `rip` was `0x7ff6c0ca1454` and is now `0x7ff6c0ca1456`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 21, line 45: `xor r8d, r8d`

*clear r8d*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1456 <Wipe.Wipe_Write+6>:    xor    r8d,r8d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x0                0                    * rip    0x7ff6c0ca1459     <Wipe.Wipe_Write+9>
  rbx 0x4d               77                     r9  0x7f36e8           8337128                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x4d               77                     cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6c0ca1478    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6c0ca7040    0x00007ff6c0ca7040
0x5ffe88:    0x00007ff6c0ca10c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r8d`. Before, it held 8352208 (in hex `0x7f71d0`).
- **Registers:**  `r8` was `0x7f71d0` and is now `0x0`. `rip` was `0x7ff6c0ca1456` and is now `0x7ff6c0ca1459`. The instruction is 3 bytes long (`45 31 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 21, line 46: `xor r9d, r9d`

*clear r9d*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1459 <Wipe.Wipe_Write+9>:    xor    r9d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6c0ca145c     <Wipe.Wipe_Write+12>
  rbx 0x4d               77                   * r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x4d               77                     cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6c0ca1478    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6c0ca7040    0x00007ff6c0ca7040
0x5ffe88:    0x00007ff6c0ca10c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r9d`. Before, it held 8337128 (in hex `0x7f36e8`).
- **Registers:**  `r9` was `0x7f36e8` and is now `0x0`. `rip` was `0x7ff6c0ca1459` and is now `0x7ff6c0ca145c`. The instruction is 3 bytes long (`45 31 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 21, line 47: `xor r10d, r10d`

*clear r10d*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca145c <Wipe.Wipe_Write+12>:    xor    r10d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6c0ca145f     <Wipe.Wipe_Write+15>
  rbx 0x4d               77                     r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                    * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6c0ca1478    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6c0ca7040    0x00007ff6c0ca7040
0x5ffe88:    0x00007ff6c0ca10c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r10d`. Before, it held 77 (in hex `0x4d`).
- **Registers:**  `r10` was `0x4d` and is now `0x0`. `rip` was `0x7ff6c0ca145c` and is now `0x7ff6c0ca145f`. The instruction is 3 bytes long (`45 31 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 21, line 48: `xor r11d, r11d`

*clear r11d*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca145f <Wipe.Wipe_Write+15>:    xor    r11d,r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6c0ca1462     <Wipe.Wipe_Write+18>
  rbx 0x4d               77                     r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6c0ca1478    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6c0ca7040    0x00007ff6c0ca7040
0x5ffe88:    0x00007ff6c0ca10c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r11d`. Before, it held 6291080 (in hex `0x5ffe88`).
- **Registers:**  `r11` was `0x5ffe88` and is now `0x0`. `rip` was `0x7ff6c0ca145f` and is now `0x7ff6c0ca1462`. The instruction is 3 bytes long (`45 31 db`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 21, line 49: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1462 <Wipe.Wipe_Write+18>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6c0ca1478     <main.main_Show>
  rbx 0x4d               77                     r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c0ca7040
0x5ffe80:    0x00007ff6c0ca7040    0x00007ff6c0ca10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6c0ca1478`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6c0ca1462` and is now `0x7ff6c0ca1478`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `78 14 ca c0 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 14 of 21, line 67: `mov edx, r10d`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1478 <main.main_Show>:    mov    edx,r10d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6c0ca147b     <main.main_Show+3>
  rbx 0x4d               77                     r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c0ca7040
0x5ffe80:    0x00007ff6c0ca7040    0x00007ff6c0ca10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r10d` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r10d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6c0ca1478` and is now `0x7ff6c0ca147b`. The instruction is 3 bytes long (`44 89 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 21, line 68: `mov r8d, ebx`

*load the second number*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca147b <main.main_Show+3>:    mov    r8d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x4d               77                   * rip    0x7ff6c0ca147e     <main.main_Show+6>
  rbx 0x4d               77                     r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c0ca7040
0x5ffe80:    0x00007ff6c0ca7040    0x00007ff6c0ca10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r8d`. The number is 77 (in hex `0x4d`). Before, `r8d` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x0` and is now `0x4d`. `rip` was `0x7ff6c0ca147b` and is now `0x7ff6c0ca147e`. The instruction is 3 bytes long (`41 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 21, line 69: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca147e <main.main_Show+6>:    lea    rcx,[rip+0x1b7b]        # 0x7ff6c0ca3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x4d               77                   * rip    0x7ff6c0ca1485     <main.main_Show+13>
  rbx 0x4d               77                     r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff6c0ca3000     140697773158400        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c0ca7040
0x5ffe80:    0x00007ff6c0ca7040    0x00007ff6c0ca10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c0ca3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff6c0ca3000`. `rip` was `0x7ff6c0ca147e` and is now `0x7ff6c0ca1485`. The instruction is 7 bytes long (`48 8d 0d 7b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 21, line 70: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1485 <main.main_Show+13>:    call   0x7ff6c0ca25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1a               26                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c0ca148a     <main.main_Pop_Regi…
  rbx 0x4d               77                   * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x000000000000004d    0x0000000000000000
0x5ffe80:    0x00007ff6c0ca7040    0x00007ff6c0ca10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 26 (in hex `0x1a`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1a`. `rcx` was `0x7ff6c0ca3000` and is now `0x5ffdb0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x4d` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa7e`. `r11` was `0x0` and is now `0x5ffcb0`. `rip` was `0x7ff6c0ca1485` and is now `0x7ff6c0ca148a`. The instruction is 5 bytes long (`e8 56 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 21, line 72: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca148a <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c0ca148c     <main.main_Pop_Regi…
  rbx 0x4d               77                     r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x000000000000004d    0x0000000000000000
0x5ffe80:    0x00007ff6c0ca7040    0x00007ff6c0ca10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 26 (in hex `0x1a`).
- **Registers:**  `rax` was `0x1a` and is now `0x0`. `rip` was `0x7ff6c0ca148a` and is now `0x7ff6c0ca148c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 21, line 73: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca148c <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c0ca1490     <main.main_Pop_Regi…
  rbx 0x4d               77                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6c0ca7040    0x00007ff6c0ca10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6c0ca14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff6c0ca148c` and is now `0x7ff6c0ca1490`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 20 of 21, line 74: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1490 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c0ca1491     <main.main_Pop_Regi…
* rbx 0x7ff6c0ca7040     140697773174848        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6c0ca10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6c0ca14a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6c0ca7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x4d` and is now `0x7ff6c0ca7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6c0ca1490` and is now `0x7ff6c0ca1491`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 ca c0 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 21 of 21, line 75: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6c0ca1491 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c0ca10c9     <__tmainCRTStartup+…
  rbx 0x7ff6c0ca7040     140697773174848        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7eded0           8314576                es     0x2b               43
  rbp 0x7ff6c0ca7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7ede50           8314448                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6c0ca14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/28xb 0x7ff6c0ca3000
0x7ff6c0ca3000 <__data_start__>:    0x72    0x31    0x30    0x20    0x68    0x6f    0x6c    0x64
0x7ff6c0ca3008 <__data_start__+8>:    0x73    0x20    0x25    0x64    0x2c    0x20    0x72    0x62
0x7ff6c0ca3010 <__data_start__+16>:    0x78    0x20    0x68    0x6f    0x6c    0x64    0x73    0x20
0x7ff6c0ca3018 <__data_start__+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6c0ca10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6c0ca1491` and is now `0x7ff6c0ca10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 ca c0 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `align.asm`: the source code

```nasm
;
; FILE: align.asm
;
; DESCRIPTION:
; Looks at the last digit of rsp.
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
  db        "at the start %d, before the call %d", 10, 0        ; line for both

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the lowest four bits of rsp at two places.
;
; @details The call to main has pushed 8 bytes. So 8 is what we find.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  mov       eax, esp                                            ; copy the lower half of rsp
  sub       rsp, 40                                             ; reserve space on the stack
.main_Calculate:
  and       eax, 15                                             ; keep the lowest four bits
  mov       ecx, esp                                            ; copy the lower half of rsp
  and       ecx, 15                                             ; keep the lowest four bits
.main_Show:
  mov       r8d, ecx                                            ; load the second number
  mov       edx, eax                                            ; load the first number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                          | **What it does**                                             |
| -------- | ------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                     | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                                   | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                     | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                   | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                                           | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "at the start %d, before the call %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                                   | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `main:`                                           | The function `main` begins here. What it does: Shows the lowest four bits of rsp at two places. |
| 41       | `.main_Push_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 42       | `mov eax, esp`                                    | It copies the number in `esp` into `eax`. `esp` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 43       | `sub rsp, 40`                                     | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 44       | `.main_Calculate:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Calculate`. |
| 45       | `and eax, 15`                                     | It keeps the bits of `eax` where the number 15 also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 46       | `mov ecx, esp`                                    | It copies the number in `esp` into `ecx`. `esp` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 47       | `and ecx, 15`                                     | It keeps the bits of `ecx` where the number 15 also has a 1, and sets all others to 0. Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 48       | `.main_Show:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 49       | `mov r8d, ecx`                                    | It copies the number in `ecx` into `r8d`. `ecx` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 50       | `mov edx, eax`                                    | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 51       | `lea rcx, [Text]`                                 | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 52       | `call printf`                                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 53       | `.main_Pop_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 54       | `xor eax, eax`                                    | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 55       | `add rsp, 40`                                     | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 56       | `ret`                                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `align` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK038
PS> nasm -f win64 align.asm
PS> gcc align.obj -o align.exe
PS> gdb -q .\align.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff66f161450 in main ()
(gdb) x/i $rip
=> 0x7ff66f161450 <main>:    mov    eax,esp
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 38 align
```

#### Step 1 of 12, line 42: `mov eax, esp`

*copy the lower half of rsp*

```text
(gdb) x/i $rip
=> 0x7ff66f161450 <main>:    mov    eax,esp
(gdb) stepi
(gdb) info registers
* rax 0x5ffe88           6291080                r8  0x6c71e0           7107040              * rip    0x7ff66f161452     <main+2>
  rbx 0x7ff66f167040     140696402423872        r9  0x6c36f8           7091960                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x63e53c1bae17     109836207107607        cs     0x33               51
  rdx 0x6bdef0           7069424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bdef0           7069424                es     0x2b               43
  rbp 0x7ff66f167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x6bde70           7069296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff66f1610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff66f161480    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/37xb 0x7ff66f163000
0x7ff66f163000 <__data_start__>:    0x61    0x74    0x20    0x74    0x68    0x65    0x20    0x73
0x7ff66f163008 <__data_start__+8>:    0x74    0x61    0x72    0x74    0x20    0x25    0x64    0x2c
0x7ff66f163010 <__data_start__+16>:    0x20    0x62    0x65    0x66    0x6f    0x72    0x65    0x20
0x7ff66f163018 <__data_start__+24>:    0x74    0x68    0x65    0x20    0x63    0x61    0x6c    0x6c
0x7ff66f163020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `esp` into `eax`. The number is 6291080 (in hex `0x5ffe88`). Before, `eax` held `0x6f167170`. That old number is gone now. `esp` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff66f167170` and is now `0x5ffe88`. `rip` was `0x7ff66f161450` and is now `0x7ff66f161452`. The instruction is 2 bytes long (`89 e0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 12, line 43: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff66f161452 <main+2>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x5ffe88           6291080                r8  0x6c71e0           7107040              * rip    0x7ff66f161456     <main.main_Calculat…
  rbx 0x7ff66f167040     140696402423872        r9  0x6c36f8           7091960                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x63e53c1bae17     109836207107607        cs     0x33               51
  rdx 0x6bdef0           7069424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bdef0           7069424                es     0x2b               43
  rbp 0x7ff66f167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6bde70           7069296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff66f167040
0x5ffe80:    0x0000000000000001    0x00007ff66f1610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/37xb 0x7ff66f163000
0x7ff66f163000 <__data_start__>:    0x61    0x74    0x20    0x74    0x68    0x65    0x20    0x73
0x7ff66f163008 <__data_start__+8>:    0x74    0x61    0x72    0x74    0x20    0x25    0x64    0x2c
0x7ff66f163010 <__data_start__+16>:    0x20    0x62    0x65    0x66    0x6f    0x72    0x65    0x20
0x7ff66f163018 <__data_start__+24>:    0x74    0x68    0x65    0x20    0x63    0x61    0x6c    0x6c
0x7ff66f163020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff66f161452` and is now `0x7ff66f161456`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 12, line 45: `and eax, 15`

*keep the lowest four bits*

```text
(gdb) x/i $rip
=> 0x7ff66f161456 <main.main_Calculate>:    and    eax,0xf
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r8  0x6c71e0           7107040              * rip    0x7ff66f161459     <main.main_Calculat…
  rbx 0x7ff66f167040     140696402423872        r9  0x6c36f8           7091960              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x63e53c1bae17     109836207107607        cs     0x33               51
  rdx 0x6bdef0           7069424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bdef0           7069424                es     0x2b               43
  rbp 0x7ff66f167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde70           7069296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff66f167040
0x5ffe80:    0x0000000000000001    0x00007ff66f1610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/37xb 0x7ff66f163000
0x7ff66f163000 <__data_start__>:    0x61    0x74    0x20    0x74    0x68    0x65    0x20    0x73
0x7ff66f163008 <__data_start__+8>:    0x74    0x61    0x72    0x74    0x20    0x25    0x64    0x2c
0x7ff66f163010 <__data_start__+16>:    0x20    0x62    0x65    0x66    0x6f    0x72    0x65    0x20
0x7ff66f163018 <__data_start__+24>:    0x74    0x68    0x65    0x20    0x63    0x61    0x6c    0x6c
0x7ff66f163020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0101 1111 1111 1110 1000 1000 first0000 0000 0000 0000 0000 0000 0000 1111 second0000 0000 0000 0000 0000 0000 0000 1000 result = 8`
- **Registers:**  `rax` was `0x5ffe88` and is now `0x8`. `rip` was `0x7ff66f161456` and is now `0x7ff66f161459`. The instruction is 3 bytes long (`83 e0 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 12, line 46: `mov ecx, esp`

*copy the lower half of rsp*

```text
(gdb) x/i $rip
=> 0x7ff66f161459 <main.main_Calculate+3>:    mov    ecx,esp
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x6c71e0           7107040              * rip    0x7ff66f16145b     <main.main_Calculat…
  rbx 0x7ff66f167040     140696402423872        r9  0x6c36f8           7091960                eflags 0x202              [ IF ]
* rcx 0x5ffe60           6291040                r10 0x63e53c1bae17     109836207107607        cs     0x33               51
  rdx 0x6bdef0           7069424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bdef0           7069424                es     0x2b               43
  rbp 0x7ff66f167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde70           7069296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff66f167040
0x5ffe80:    0x0000000000000001    0x00007ff66f1610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/37xb 0x7ff66f163000
0x7ff66f163000 <__data_start__>:    0x61    0x74    0x20    0x74    0x68    0x65    0x20    0x73
0x7ff66f163008 <__data_start__+8>:    0x74    0x61    0x72    0x74    0x20    0x25    0x64    0x2c
0x7ff66f163010 <__data_start__+16>:    0x20    0x62    0x65    0x66    0x6f    0x72    0x65    0x20
0x7ff66f163018 <__data_start__+24>:    0x74    0x68    0x65    0x20    0x63    0x61    0x6c    0x6c
0x7ff66f163020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `esp` into `ecx`. The number is 6291040 (in hex `0x5ffe60`). Before, `ecx` held `1`. That old number is gone now. `esp` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x5ffe60`. `rip` was `0x7ff66f161459` and is now `0x7ff66f16145b`. The instruction is 2 bytes long (`89 e1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 12, line 47: `and ecx, 15`

*keep the lowest four bits*

```text
(gdb) x/i $rip
=> 0x7ff66f16145b <main.main_Calculate+5>:    and    ecx,0xf
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x6c71e0           7107040              * rip    0x7ff66f16145e     <main.main_Show>
  rbx 0x7ff66f167040     140696402423872        r9  0x6c36f8           7091960              * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x63e53c1bae17     109836207107607        cs     0x33               51
  rdx 0x6bdef0           7069424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bdef0           7069424                es     0x2b               43
  rbp 0x7ff66f167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde70           7069296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff66f167040
0x5ffe80:    0x0000000000000001    0x00007ff66f1610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/37xb 0x7ff66f163000
0x7ff66f163000 <__data_start__>:    0x61    0x74    0x20    0x74    0x68    0x65    0x20    0x73
0x7ff66f163008 <__data_start__+8>:    0x74    0x61    0x72    0x74    0x20    0x25    0x64    0x2c
0x7ff66f163010 <__data_start__+16>:    0x20    0x62    0x65    0x66    0x6f    0x72    0x65    0x20
0x7ff66f163018 <__data_start__+24>:    0x74    0x68    0x65    0x20    0x63    0x61    0x6c    0x6c
0x7ff66f163020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0101 1111 1111 1110 0110 0000 first0000 0000 0000 0000 0000 0000 0000 1111 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rcx` was `0x5ffe60` and is now `0x0`. `rip` was `0x7ff66f16145b` and is now `0x7ff66f16145e`. The instruction is 3 bytes long (`83 e1 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 12, line 49: `mov r8d, ecx`

*load the second number*

```text
(gdb) x/i $rip
=> 0x7ff66f16145e <main.main_Show>:    mov    r8d,ecx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                    * r8  0x0                0                    * rip    0x7ff66f161461     <main.main_Show+3>
  rbx 0x7ff66f167040     140696402423872        r9  0x6c36f8           7091960                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x63e53c1bae17     109836207107607        cs     0x33               51
  rdx 0x6bdef0           7069424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bdef0           7069424                es     0x2b               43
  rbp 0x7ff66f167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde70           7069296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff66f167040
0x5ffe80:    0x0000000000000001    0x00007ff66f1610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/37xb 0x7ff66f163000
0x7ff66f163000 <__data_start__>:    0x61    0x74    0x20    0x74    0x68    0x65    0x20    0x73
0x7ff66f163008 <__data_start__+8>:    0x74    0x61    0x72    0x74    0x20    0x25    0x64    0x2c
0x7ff66f163010 <__data_start__+16>:    0x20    0x62    0x65    0x66    0x6f    0x72    0x65    0x20
0x7ff66f163018 <__data_start__+24>:    0x74    0x68    0x65    0x20    0x63    0x61    0x6c    0x6c
0x7ff66f163020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `r8d`. The number is `0`. Before, `r8d` held `0x6c71e0`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x6c71e0` and is now `0x0`. `rip` was `0x7ff66f16145e` and is now `0x7ff66f161461`. The instruction is 3 bytes long (`41 89 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 12, line 50: `mov edx, eax`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff66f161461 <main.main_Show+3>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x0                0                    * rip    0x7ff66f161463     <main.main_Show+5>
  rbx 0x7ff66f167040     140696402423872        r9  0x6c36f8           7091960                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x63e53c1bae17     109836207107607        cs     0x33               51
* rdx 0x8                8                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bdef0           7069424                es     0x2b               43
  rbp 0x7ff66f167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde70           7069296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff66f167040
0x5ffe80:    0x0000000000000001    0x00007ff66f1610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/37xb 0x7ff66f163000
0x7ff66f163000 <__data_start__>:    0x61    0x74    0x20    0x74    0x68    0x65    0x20    0x73
0x7ff66f163008 <__data_start__+8>:    0x74    0x61    0x72    0x74    0x20    0x25    0x64    0x2c
0x7ff66f163010 <__data_start__+16>:    0x20    0x62    0x65    0x66    0x6f    0x72    0x65    0x20
0x7ff66f163018 <__data_start__+24>:    0x74    0x68    0x65    0x20    0x63    0x61    0x6c    0x6c
0x7ff66f163020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `8`. Before, `edx` held `0x6bdef0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6bdef0` and is now `0x8`. `rip` was `0x7ff66f161461` and is now `0x7ff66f161463`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 12, line 51: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff66f161463 <main.main_Show+5>:    lea    rcx,[rip+0x1b96]        # 0x7ff66f163000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x0                0                    * rip    0x7ff66f16146a     <main.main_Show+12>
  rbx 0x7ff66f167040     140696402423872        r9  0x6c36f8           7091960                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff66f163000     140696402407424        r10 0x63e53c1bae17     109836207107607        cs     0x33               51
  rdx 0x8                8                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bdef0           7069424                es     0x2b               43
  rbp 0x7ff66f167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde70           7069296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff66f167040
0x5ffe80:    0x0000000000000001    0x00007ff66f1610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/37xb 0x7ff66f163000
0x7ff66f163000 <__data_start__>:    0x61    0x74    0x20    0x74    0x68    0x65    0x20    0x73
0x7ff66f163008 <__data_start__+8>:    0x74    0x61    0x72    0x74    0x20    0x25    0x64    0x2c
0x7ff66f163010 <__data_start__+16>:    0x20    0x62    0x65    0x66    0x6f    0x72    0x65    0x20
0x7ff66f163018 <__data_start__+24>:    0x74    0x68    0x65    0x20    0x63    0x61    0x6c    0x6c
0x7ff66f163020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff66f163000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff66f163000`. `rip` was `0x7ff66f161463` and is now `0x7ff66f16146a`. The instruction is 7 bytes long (`48 8d 0d 96 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 12, line 52: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff66f16146a <main.main_Show+12>:    call   0x7ff66f1625c0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66f16146f     <main.main_Pop_Regi…
  rbx 0x7ff66f167040     140696402423872      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bdef0           7069424                es     0x2b               43
  rbp 0x7ff66f167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde70           7069296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000008
0x5ffe70:    0x0000000000000000    0x00000000006c36f8
0x5ffe80:    0x0000000000000001    0x00007ff66f1610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/37xb 0x7ff66f163000
0x7ff66f163000 <__data_start__>:    0x61    0x74    0x20    0x74    0x68    0x65    0x20    0x73
0x7ff66f163008 <__data_start__+8>:    0x74    0x61    0x72    0x74    0x20    0x25    0x64    0x2c
0x7ff66f163010 <__data_start__+16>:    0x20    0x62    0x65    0x66    0x6f    0x72    0x65    0x20
0x7ff66f163018 <__data_start__+24>:    0x74    0x68    0x65    0x20    0x63    0x61    0x6c    0x6c
0x7ff66f163020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x8` and is now `0x22`. `rcx` was `0x7ff66f163000` and is now `0x5ffdb0`. `rdx` was `0x8` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x6c36f8` and is now `0x2042`. `r10` was `0x63e53c1bae17` and is now `0x5ffa7f`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff66f16146a` and is now `0x7ff66f16146f`. The instruction is 5 bytes long (`e8 51 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 12, line 54: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff66f16146f <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66f161471     <main.main_Pop_Regi…
  rbx 0x7ff66f167040     140696402423872        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bdef0           7069424                es     0x2b               43
  rbp 0x7ff66f167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde70           7069296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000008
0x5ffe70:    0x0000000000000000    0x00000000006c36f8
0x5ffe80:    0x0000000000000001    0x00007ff66f1610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/37xb 0x7ff66f163000
0x7ff66f163000 <__data_start__>:    0x61    0x74    0x20    0x74    0x68    0x65    0x20    0x73
0x7ff66f163008 <__data_start__+8>:    0x74    0x61    0x72    0x74    0x20    0x25    0x64    0x2c
0x7ff66f163010 <__data_start__+16>:    0x20    0x62    0x65    0x66    0x6f    0x72    0x65    0x20
0x7ff66f163018 <__data_start__+24>:    0x74    0x68    0x65    0x20    0x63    0x61    0x6c    0x6c
0x7ff66f163020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x7ff66f16146f` and is now `0x7ff66f161471`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 12, line 55: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff66f161471 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66f161475     <main.main_Pop_Regi…
  rbx 0x7ff66f167040     140696402423872        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bdef0           7069424                es     0x2b               43
  rbp 0x7ff66f167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6bde70           7069296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff66f1610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff66f161480    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/37xb 0x7ff66f163000
0x7ff66f163000 <__data_start__>:    0x61    0x74    0x20    0x74    0x68    0x65    0x20    0x73
0x7ff66f163008 <__data_start__+8>:    0x74    0x61    0x72    0x74    0x20    0x25    0x64    0x2c
0x7ff66f163010 <__data_start__+16>:    0x20    0x62    0x65    0x66    0x6f    0x72    0x65    0x20
0x7ff66f163018 <__data_start__+24>:    0x74    0x68    0x65    0x20    0x63    0x61    0x6c    0x6c
0x7ff66f163020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff66f161471` and is now `0x7ff66f161475`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 12 of 12, line 56: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff66f161475 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66f1610c9     <__tmainCRTStartup+…
  rbx 0x7ff66f167040     140696402423872        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bdef0           7069424                es     0x2b               43
  rbp 0x7ff66f167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6bde70           7069296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff66f161480
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/37xb 0x7ff66f163000
0x7ff66f163000 <__data_start__>:    0x61    0x74    0x20    0x74    0x68    0x65    0x20    0x73
0x7ff66f163008 <__data_start__+8>:    0x74    0x61    0x72    0x74    0x20    0x25    0x64    0x2c
0x7ff66f163010 <__data_start__+16>:    0x20    0x62    0x65    0x66    0x6f    0x72    0x65    0x20
0x7ff66f163018 <__data_start__+24>:    0x74    0x68    0x65    0x20    0x63    0x61    0x6c    0x6c
0x7ff66f163020 <__data_start__+32>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff66f1610c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff66f161475` and is now `0x7ff66f1610c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 16 6f f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `many.asm`: the source code

```nasm
;
; FILE: many.asm
;
; DESCRIPTION:
; Calls a function with more numbers than registers.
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
  db        "%d %d %d %d %d %d %d", 10, 0                       ; line with seven numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Hands seven numbers to printf.
;
; @details The first ones go into registers, and the last ones onto the stack.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 72                                             ; 32 bytes, four places, 8 more
.main_Registers:
  lea       rcx, [Text]                                         ; place 1: the line
  mov       edx, 1                                              ; place 2: first number
  mov       r8d, 2                                              ; place 3: second number
  mov       r9d, 3                                              ; place 4: third number
.main_Stack:
  mov       qword [rsp+32], 4                                   ; place 5: fourth number
  mov       qword [rsp+40], 5                                   ; place 6: fifth number
  mov       qword [rsp+48], 6                                   ; place 7: sixth number
  mov       qword [rsp+56], 7                                   ; place 8: seventh number
  call      printf                                              ; show all of them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 72                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                           | **What it does**                                             |
| -------- | ---------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                      | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                    | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                      | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                    | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                            | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "%d %d %d %d %d %d %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                    | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `main:`                            | The function `main` begins here. What it does: Hands seven numbers to printf. |
| 41       | `.main_Push_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 42       | `sub rsp, 72`                      | It makes `rsp` 72 smaller. That takes 72 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 43       | `.main_Registers:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Registers`. |
| 44       | `lea rcx, [Text]`                  | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 45       | `mov edx, 1`                       | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 46       | `mov r8d, 2`                       | It puts the number 2 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 47       | `mov r9d, 3`                       | It puts the number 3 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 48       | `.main_Stack:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Stack`. |
| 49       | `mov qword [rsp+32], 4`            | It copies the number 4 into the memory at the address in `rsp` plus 32 (8 bytes). The old number there is gone. No flag changes. |
| 50       | `mov qword [rsp+40], 5`            | It copies the number 5 into the memory at the address in `rsp` plus 40 (8 bytes). The old number there is gone. No flag changes. |
| 51       | `mov qword [rsp+48], 6`            | It copies the number 6 into the memory at the address in `rsp` plus 48 (8 bytes). The old number there is gone. No flag changes. |
| 52       | `mov qword [rsp+56], 7`            | It copies the number 7 into the memory at the address in `rsp` plus 56 (8 bytes). The old number there is gone. No flag changes. |
| 53       | `call printf`                      | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 54       | `.main_Pop_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 55       | `xor eax, eax`                     | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 56       | `add rsp, 72`                      | It adds 72 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 57       | `ret`                              | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `many` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK038
PS> nasm -f win64 many.asm
PS> gcc many.obj -o many.exe
PS> gdb -q .\many.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff629e61450 in main ()
(gdb) x/i $rip
=> 0x7ff629e61450 <main>:    sub    rsp,0x48
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 38 many
```

#### Step 1 of 13, line 42: `sub rsp, 72`

*32 bytes, four places, 8 more*

```text
(gdb) x/i $rip
=> 0x7ff629e61450 <main>:    sub    rsp,0x48
(gdb) stepi
(gdb) info registers
  rax 0x7ff629e67170     140695241650544        r8  0x7171c0           7434688              * rip    0x7ff629e61454     <main.main_Register…
  rbx 0x7ff629e67040     140695241650240        r9  0x7136d8           7419608              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5a0d9a6dcf8      6188404497656          cs     0x33               51
  rdx 0x70ded0           7397072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff629e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff629e67040
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 72 = 6291008 and puts the result into `rsp`. It makes room on the stack: 72 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe40`. `rip` was `0x7ff629e61450` and is now `0x7ff629e61454`. The instruction is 4 bytes long (`48 83 ec 48`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

**This page shows the steps 1 to 1 of the 13 steps of `many`.** You find all of them in the extra book [27-convention.pdf](../textbook/steps/27-convention.pdf).

The other steps follow in [Week 39a](../WEEK039/WEEK039a.md).

---

## More Programs

The extra book [27-convention.pdf](../textbook/steps/27-convention.pdf) shows the steps of the other programs of this chapter, too: `box` (32), `broken` (10), `digit` (16), `five` (15), `fixed` (10), `order` (9).

[Back to Week 38](WEEK038.md)
