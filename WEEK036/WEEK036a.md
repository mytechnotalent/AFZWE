# Week 36a: Every Line and Every Step in GDB

This is the second notebook of [Week 36](WEEK036.md), *Frames: Local Variables and rbp as a Fixed Point*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `average.asm`: the source code

```nasm
;
; FILE: average.asm
;
; DESCRIPTION:
; A function with room of its own.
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
  db        "average %d, rest %d", 10, 0                        ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calculates and shows the average of three numbers.
;
; @details sum lies at rbp-4 and rest at rbp-8.
;
; @param   ecx  the first number
; @param   edx  the second number
; @param   r8d  the third number
; @retval  None
;
Show_Average:
.Show_Average_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 48                                             ; room for the numbers and printf
.Show_Average_Add:
  mov       [rbp-4], ecx                                        ; sum is the first number
  add       [rbp-4], edx                                        ; add the second number
  add       [rbp-4], r8d                                        ; add the third number
.Show_Average_Divide:
  mov       eax, [rbp-4]                                        ; load the sum
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 3                                              ; three numbers
  div       ecx                                                 ; eax is the average
  mov       [rbp-8], edx                                        ; keep the rest
.Show_Average_Show:
  mov       edx, eax                                            ; load the average
  mov       r8d, [rbp-8]                                        ; load the rest
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.Show_Average_Pop_Registers:
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller

;
; @brief   Shows two averages.
;
; @details Each call gets a fresh frame.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 10                                             ; load the first number
  mov       edx, 20                                             ; load the second number
  mov       r8d, 60                                             ; load the third number
  call      Show_Average                                        ; calculate and show
  mov       ecx, 1                                              ; load the first number
  mov       edx, 2                                              ; load the second number
  mov       r8d, 5                                              ; load the third number
  call      Show_Average                                        ; calculate and show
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
| 22       | `section .data`                   | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                           | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "average %d, rest %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                   | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `Show_Average:`                   | The function `Show_Average` begins here. What it does: Calculates and shows the average of three numbers. |
| 43       | `.Show_Average_Push_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Average_Push_Registers`. |
| 44       | `push rbp`                        | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 45       | `mov rbp, rsp`                    | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 46       | `sub rsp, 48`                     | It makes `rsp` 48 smaller. That takes 48 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `.Show_Average_Add:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Average_Add`. |
| 48       | `mov [rbp-4], ecx`                | It copies the number in `ecx` into the memory at the address in `rbp` minus 4 (4 bytes). The old number there is gone. No flag changes. |
| 49       | `add [rbp-4], edx`                | It adds the number in `edx` to the memory at the address in `rbp` minus 4 (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 50       | `add [rbp-4], r8d`                | It adds the number in `r8d` to the memory at the address in `rbp` minus 4 (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 51       | `.Show_Average_Divide:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Average_Divide`. |
| 52       | `mov eax, [rbp-4]`                | It goes to the memory at the address in `rbp` minus 4, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 53       | `xor edx, edx`                    | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 54       | `mov ecx, 3`                      | It puts the number 3 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 55       | `div ecx`                         | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 56       | `mov [rbp-8], edx`                | It copies the number in `edx` into the memory at the address in `rbp` minus 8 (4 bytes). The old number there is gone. No flag changes. |
| 57       | `.Show_Average_Show:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Average_Show`. |
| 58       | `mov edx, eax`                    | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 59       | `mov r8d, [rbp-8]`                | It goes to the memory at the address in `rbp` minus 8, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 60       | `lea rcx, [Text]`                 | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `call printf`                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 62       | `.Show_Average_Pop_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Average_Pop_Registers`. |
| 63       | `mov rsp, rbp`                    | It copies the number in `rbp` into `rsp`. `rbp` keeps its number, the old number in `rsp` is gone. No flag changes. |
| 64       | `pop rbp`                         | It takes the top number from the stack and puts it into `rbp`, then `rsp` becomes 8 larger. No flag changes. |
| 65       | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 75       | `main:`                           | The function `main` begins here. What it does: Shows two averages. |
| 76       | `.main_Push_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 77       | `sub rsp, 40`                     | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 78       | `mov ecx, 10`                     | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 79       | `mov edx, 20`                     | It puts the number 20 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 80       | `mov r8d, 60`                     | It puts the number 60 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 81       | `call Show_Average`               | It calls the function `Show_Average`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Average`. When `Show_Average` is done, its `ret` comes back to the next line. What `Show_Average` does: Calculates and shows the average of three numbers. |
| 82       | `mov ecx, 1`                      | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 83       | `mov edx, 2`                      | It puts the number 2 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 84       | `mov r8d, 5`                      | It puts the number 5 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 85       | `call Show_Average`               | It calls the function `Show_Average`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Average`. When `Show_Average` is done, its `ret` comes back to the next line. What `Show_Average` does: Calculates and shows the average of three numbers. |
| 86       | `.main_Pop_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 87       | `xor eax, eax`                    | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 88       | `add rsp, 40`                     | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 89       | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `average` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK036
PS> nasm -f win64 average.asm
PS> gcc average.obj -o average.exe
PS> gdb -q .\average.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff658011488 in main ()
(gdb) x/i $rip
=> 0x7ff658011488 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 36 average
```

#### Step 1 of 48, line 77: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff658011488 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff658017170     140696015171952        r8  0x7271e0           7500256              * rip    0x7ff65801148c     <main+4>
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x71def0           7462640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff658011488` and is now `0x7ff65801148c`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 48, line 78: `mov ecx, 10`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff65801148c <main+4>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ff658017170     140696015171952        r8  0x7271e0           7500256              * rip    0x7ff658011491     <main+9>
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
* rcx 0xa                10                     r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x71def0           7462640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0xa`. `rip` was `0x7ff65801148c` and is now `0x7ff658011491`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 48, line 79: `mov edx, 20`

*load the second number*

```text
(gdb) x/i $rip
=> 0x7ff658011491 <main+9>:    mov    edx,0x14
(gdb) stepi
(gdb) info registers
  rax 0x7ff658017170     140696015171952        r8  0x7271e0           7500256              * rip    0x7ff658011496     <main+14>
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
* rdx 0x14               20                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 20 (in hex `0x14`) into `edx`. That fills 4 bytes. Before, `edx` held `0x71def0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x71def0` and is now `0x14`. `rip` was `0x7ff658011491` and is now `0x7ff658011496`. The instruction is 5 bytes long (`ba 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 48, line 80: `mov r8d, 60`

*load the third number*

```text
(gdb) x/i $rip
=> 0x7ff658011496 <main+14>:    mov    r8d,0x3c
(gdb) stepi
(gdb) info registers
  rax 0x7ff658017170     140696015171952      * r8  0x3c               60                   * rip    0x7ff65801149c     <main+20>
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x14               20                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x7271e0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7271e0` and is now `0x3c`. `rip` was `0x7ff658011496` and is now `0x7ff65801149c`. The instruction is 6 bytes long (`41 b8 3c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 48, line 81: `call Show_Average`

*calculate and show*

```text
(gdb) x/i $rip
=> 0x7ff65801149c <main+20>:    call   0x7ff658011450 <Show_Average.Show_Average_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff658017170     140696015171952        r8  0x3c               60                   * rip    0x7ff658011450     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x14               20                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6580114a1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff658017040    0x0000000000000001
0x5ffe88:    0x00007ff6580110c9    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6580114a1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Average`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff65801149c` and is now `0x7ff658011450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `a1 14 01 58 f6 7f 00 00`. As a number that is `0x7ff6580114a1`.

#### Step 6 of 48, line 44: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x7ff658011450 <Show_Average.Show_Average_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ff658017170     140696015171952        r8  0x3c               60                   * rip    0x7ff658011451     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x14               20                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff658017048` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff658011450` and is now `0x7ff658011451`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `48 70 01 58 f6 7f 00 00`. As a number that is `0x7ff658017048`.

#### Step 7 of 48, line 45: `mov rbp, rsp`

*the frame begins here*

```text
(gdb) x/i $rip
=> 0x7ff658011451 <Show_Average.Show_Average_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ff658017170     140696015171952        r8  0x3c               60                   * rip    0x7ff658011454     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x14               20                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
* rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is 6291024 (in hex `0x5ffe50`). Before, `rbp` held `0x7ff658017048`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7ff658017048` and is now `0x5ffe50`. `rip` was `0x7ff658011451` and is now `0x7ff658011454`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 48, line 46: `sub rsp, 48`

*room for the numbers and printf*

```text
(gdb) x/i $rip
=> 0x7ff658011454 <Show_Average.Show_Average_Push_Registers+4>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff658017170     140696015171952        r8  0x3c               60                   * rip    0x7ff658011458     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176              * eflags 0x202              [ IF ]
  rcx 0xa                10                     r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x14               20                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 48 = 6290976 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe20`. `rip` was `0x7ff658011454` and is now `0x7ff658011458`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 9 of 48, line 48: `mov [rbp-4], ecx`

*sum is the first number*

```text
(gdb) x/i $rip
=> 0x7ff658011458 <Show_Average.Show_Average_Add>:    mov    DWORD PTR [rbp-0x4],ecx
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0xfd    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff658017170     140696015171952        r8  0x3c               60                   * rip    0x7ff65801145b     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x202              [ IF ]
  rcx 0xa                10                     r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x14               20                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x0000000a15f29327
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x0a    0x00    0x00    0x00
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291024 (in hex `0x5ffe50`). It calculates `rbp-0x4` and gets `0x5ffe4c`. It copies 4 bytes from `ecx` into the memory at `[rbp-4]`. The number is 10 (in hex `0xa`). Before, the memory at `[rbp-4]` held 32765 (in hex `0x7ffd`). That old number is gone now. `ecx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff658011458` and is now `0x7ff65801145b`. The instruction is 3 bytes long (`89 4d fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe4c` were `fd 7f 00 00` and are now `0a 00 00 00`. The lowest byte stands first. As a number that is 10 (in hex `0xa`).

#### Step 10 of 48, line 49: `add [rbp-4], edx`

*add the second number*

```text
(gdb) x/i $rip
=> 0x7ff65801145b <Show_Average.Show_Average_Add+3>:    add    DWORD PTR [rbp-0x4],edx
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff658017170     140696015171952        r8  0x3c               60                   * rip    0x7ff65801145e     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176              * eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x14               20                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x0000001e15f29327
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x1e    0x00    0x00    0x00
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291024 (in hex `0x5ffe50`). It calculates `rbp-0x4` and gets `0x5ffe4c`. The memory at `[rbp-4]` held 10 (in hex `0xa`). `edx` holds 20 (in hex `0x14`). The processor calculates 10 + 20 = 30 and puts the result into the memory at `[rbp-4]`.
- **Registers:**  `rip` was `0x7ff65801145b` and is now `0x7ff65801145e`. The instruction is 3 bytes long (`01 55 fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe4c` were `0a 00 00 00` and are now `1e 00 00 00`. The lowest byte stands first. As a number that is 30 (in hex `0x1e`).

#### Step 11 of 48, line 50: `add [rbp-4], r8d`

*add the third number*

```text
(gdb) x/i $rip
=> 0x7ff65801145e <Show_Average.Show_Average_Add+6>:    add    DWORD PTR [rbp-0x4],r8d
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff658017170     140696015171952        r8  0x3c               60                   * rip    0x7ff658011462     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176              * eflags 0x216              [ PF AF IF ]
  rcx 0xa                10                     r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x14               20                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x0000005a15f29327
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x5a    0x00    0x00    0x00
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291024 (in hex `0x5ffe50`). It calculates `rbp-0x4` and gets `0x5ffe4c`. The memory at `[rbp-4]` held 30 (in hex `0x1e`). `r8d` holds 60 (in hex `0x3c`). The processor calculates 30 + 60 = 90 and puts the result into the memory at `[rbp-4]`.
- **Registers:**  `rip` was `0x7ff65801145e` and is now `0x7ff658011462`. The instruction is 4 bytes long (`44 01 45 fc`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe4c` were `1e 00 00 00` and are now `5a 00 00 00`. The lowest byte stands first. As a number that is 90 (in hex `0x5a`).

#### Step 12 of 48, line 52: `mov eax, [rbp-4]`

*load the sum*

```text
(gdb) x/i $rip
=> 0x7ff658011462 <Show_Average.Show_Average_Divide>:    mov    eax,DWORD PTR [rbp-0x4]
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x5a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x5a               90                     r8  0x3c               60                   * rip    0x7ff658011465     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x216              [ PF AF IF ]
  rcx 0xa                10                     r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x14               20                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x0000005a15f29327
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x5a    0x00    0x00    0x00
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291024 (in hex `0x5ffe50`). It calculates `rbp-0x4` and gets `0x5ffe4c`. It copies 4 bytes from the memory at `[rbp-4]` into `eax`. The number is 90 (in hex `0x5a`). Before, `eax` held `0x58017170`. That old number is gone now. The memory at `[rbp-4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff658017170` and is now `0x5a`. `rip` was `0x7ff658011462` and is now `0x7ff658011465`. The instruction is 3 bytes long (`8b 45 fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe4c`: `5a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 90 (in hex `0x5a`).

#### Step 13 of 48, line 53: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff658011465 <Show_Average.Show_Average_Divide+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x3c               60                   * rip    0x7ff658011467     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176              * eflags 0x246              [ PF ZF IF ]
  rcx 0xa                10                     r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x0000005a15f29327
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rdx` was `0x14` and is now `0x0`. `rip` was `0x7ff658011465` and is now `0x7ff658011467`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 48, line 54: `mov ecx, 3`

*three numbers*

```text
(gdb) x/i $rip
=> 0x7ff658011467 <Show_Average.Show_Average_Divide+5>:    mov    ecx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r8  0x3c               60                   * rip    0x7ff65801146c     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x246              [ PF ZF IF ]
* rcx 0x3                3                      r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x0000005a15f29327
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `3` into `ecx`. That fills 4 bytes. Before, `ecx` held 10 (in hex `0xa`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0xa` and is now `0x3`. `rip` was `0x7ff658011467` and is now `0x7ff65801146c`. The instruction is 5 bytes long (`b9 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 48, line 55: `div ecx`

*eax is the average*

```text
(gdb) x/i $rip
=> 0x7ff65801146c <Show_Average.Show_Average_Divide+10>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x1e               30                     r8  0x3c               60                   * rip    0x7ff65801146e     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x0000005a15f29327
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 90. It is divided by `ecx`, which is 3. Division gives two results: 90 : 3 = 30, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x5a` and is now `0x1e`. `rip` was `0x7ff65801146c` and is now `0x7ff65801146e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 48, line 56: `mov [rbp-8], edx`

*keep the rest*

```text
(gdb) x/i $rip
=> 0x7ff65801146e <Show_Average.Show_Average_Divide+12>:    mov    DWORD PTR [rbp-0x8],edx
(gdb) x/4xb 0x5ffe48
0x5ffe48:    0x27    0x93    0xf2    0x15
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x3c               60                   * rip    0x7ff658011471     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x0000005a00000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/4xb 0x5ffe48
0x5ffe48:    0x00    0x00    0x00    0x00
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291024 (in hex `0x5ffe50`). It calculates `rbp-0x8` and gets `0x5ffe48`. It copies 4 bytes from `edx` into the memory at `[rbp-8]`. The number is `0`. Before, the memory at `[rbp-8]` held `0x15f29327`. That old number is gone now. `edx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff65801146e` and is now `0x7ff658011471`. The instruction is 3 bytes long (`89 55 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe48` were `27 93 f2 15` and are now `00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 17 of 48, line 58: `mov edx, eax`

*load the average*

```text
(gdb) x/i $rip
=> 0x7ff658011471 <Show_Average.Show_Average_Show>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x3c               60                   * rip    0x7ff658011473     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
* rdx 0x1e               30                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x0000005a00000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 30 (in hex `0x1e`). Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1e`. `rip` was `0x7ff658011471` and is now `0x7ff658011473`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 48, line 59: `mov r8d, [rbp-8]`

*load the rest*

```text
(gdb) x/i $rip
=> 0x7ff658011473 <Show_Average.Show_Average_Show+2>:    mov    r8d,DWORD PTR [rbp-0x8]
(gdb) x/4xb 0x5ffe48
0x5ffe48:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                   * r8  0x0                0                    * rip    0x7ff658011477     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x1e               30                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x0000005a00000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/4xb 0x5ffe48
0x5ffe48:    0x00    0x00    0x00    0x00
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291024 (in hex `0x5ffe50`). It calculates `rbp-0x8` and gets `0x5ffe48`. It copies 4 bytes from the memory at `[rbp-8]` into `r8d`. The number is `0`. Before, `r8d` held 60 (in hex `0x3c`). That old number is gone now. The memory at `[rbp-8]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x3c` and is now `0x0`. `rip` was `0x7ff658011473` and is now `0x7ff658011477`. The instruction is 4 bytes long (`44 8b 45 f8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe48`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 19 of 48, line 60: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff658011477 <Show_Average.Show_Average_Show+6>:    lea    rcx,[rip+0x1b82]        # 0x7ff658013000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x0                0                    * rip    0x7ff65801147e     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x7236f8           7485176                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff658013000     140696015155200        r10 0x4e4ae0e47591     86083507615121         cs     0x33               51
  rdx 0x1e               30                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000040    0x0000005a00000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff658013000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x3` and is now `0x7ff658013000`. `rip` was `0x7ff658011477` and is now `0x7ff65801147e`. The instruction is 7 bytes long (`48 8d 0d 82 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 48, line 61: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff65801147e <Show_Average.Show_Average_Show+13>:    call   0x7ff658012600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff658011483     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000005a00000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1e` and is now `0x13`. `rcx` was `0x7ff658013000` and is now `0x5ffd70`. `rdx` was `0x1e` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x7236f8` and is now `0x2042`. `r10` was `0x4e4ae0e47591` and is now `0x5ffa3f`. `r11` was `0x5ffe88` and is now `0x5ffc70`. `rip` was `0x7ff65801147e` and is now `0x7ff658011483`. The instruction is 5 bytes long (`e8 7d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 48, line 63: `mov rsp, rbp`

*release the room*

```text
(gdb) x/i $rip
=> 0x7ff658011483 <Show_Average.Show_Average_Pop_Registers>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff658011486     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff658017048    0x00007ff6580114a1
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is 6291024 (in hex `0x5ffe50`). Before, `rsp` held `0x5ffe20`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe50`. `rip` was `0x7ff658011483` and is now `0x7ff658011486`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 48, line 64: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x7ff658011486 <Show_Average.Show_Average_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff658011487     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
* rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6580114a1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff658017040    0x0000000000000001
0x5ffe88:    0x00007ff6580110c9    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7ff658017048`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbp` was `0x5ffe50` and is now `0x7ff658017048`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff658011486` and is now `0x7ff658011487`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `48 70 01 58 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 48, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff658011487 <Show_Average.Show_Average_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6580114a1     <main+25>
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6580114a1`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff658011487` and is now `0x7ff6580114a1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `a1 14 01 58 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 48, line 82: `mov ecx, 1`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff6580114a1 <main+25>:    mov    ecx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6580114a6     <main+30>
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd70`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x1`. `rip` was `0x7ff6580114a1` and is now `0x7ff6580114a6`. The instruction is 5 bytes long (`b9 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 48, line 83: `mov edx, 2`

*load the second number*

```text
(gdb) x/i $rip
=> 0x7ff6580114a6 <main+30>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6580114ab     <main+35>
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff6580114a6` and is now `0x7ff6580114ab`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 48, line 84: `mov r8d, 5`

*load the third number*

```text
(gdb) x/i $rip
=> 0x7ff6580114ab <main+35>:    mov    r8d,0x5
(gdb) stepi
(gdb) info registers
  rax 0x13               19                   * r8  0x5                5                    * rip    0x7ff6580114b1     <main+41>
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `5` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x5`. `rip` was `0x7ff6580114ab` and is now `0x7ff6580114b1`. The instruction is 6 bytes long (`41 b8 05 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 48, line 85: `call Show_Average`

*calculate and show*

```text
(gdb) x/i $rip
=> 0x7ff6580114b1 <main+41>:    call   0x7ff658011450 <Show_Average.Show_Average_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x5                5                    * rip    0x7ff658011450     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6580114b6    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff658017040    0x0000000000000001
0x5ffe88:    0x00007ff6580110c9    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6580114b6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Average`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6580114b1` and is now `0x7ff658011450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `b6 14 01 58 f6 7f 00 00`. As a number that is `0x7ff6580114b6`.

#### Step 28 of 48, line 44: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x7ff658011450 <Show_Average.Show_Average_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x5                5                    * rip    0x7ff658011451     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff658017048` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff658011450` and is now `0x7ff658011451`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `48 70 01 58 f6 7f 00 00`. As a number that is `0x7ff658017048`.

#### Step 29 of 48, line 45: `mov rbp, rsp`

*the frame begins here*

```text
(gdb) x/i $rip
=> 0x7ff658011451 <Show_Average.Show_Average_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x5                5                    * rip    0x7ff658011454     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
* rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is 6291024 (in hex `0x5ffe50`). Before, `rbp` held `0x7ff658017048`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7ff658017048` and is now `0x5ffe50`. `rip` was `0x7ff658011451` and is now `0x7ff658011454`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 48, line 46: `sub rsp, 48`

*room for the numbers and printf*

```text
(gdb) x/i $rip
=> 0x7ff658011454 <Show_Average.Show_Average_Push_Registers+4>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x5                5                    * rip    0x7ff658011458     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000005a00000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 48 = 6290976 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe20`. `rip` was `0x7ff658011454` and is now `0x7ff658011458`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 31 of 48, line 48: `mov [rbp-4], ecx`

*sum is the first number*

```text
(gdb) x/i $rip
=> 0x7ff658011458 <Show_Average.Show_Average_Add>:    mov    DWORD PTR [rbp-0x4],ecx
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x5a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x5                5                    * rip    0x7ff65801145b     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000000100000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x01    0x00    0x00    0x00
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291024 (in hex `0x5ffe50`). It calculates `rbp-0x4` and gets `0x5ffe4c`. It copies 4 bytes from `ecx` into the memory at `[rbp-4]`. The number is `1`. Before, the memory at `[rbp-4]` held 90 (in hex `0x5a`). That old number is gone now. `ecx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff658011458` and is now `0x7ff65801145b`. The instruction is 3 bytes long (`89 4d fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe4c` were `5a 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 32 of 48, line 49: `add [rbp-4], edx`

*add the second number*

```text
(gdb) x/i $rip
=> 0x7ff65801145b <Show_Average.Show_Average_Add+3>:    add    DWORD PTR [rbp-0x4],edx
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x5                5                    * rip    0x7ff65801145e     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000000300000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x03    0x00    0x00    0x00
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291024 (in hex `0x5ffe50`). It calculates `rbp-0x4` and gets `0x5ffe4c`. The memory at `[rbp-4]` held `1`. `edx` holds `2`. The processor calculates 1 + 2 = 3 and puts the result into the memory at `[rbp-4]`.
- **Registers:**  `rip` was `0x7ff65801145b` and is now `0x7ff65801145e`. The instruction is 3 bytes long (`01 55 fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe4c` were `01 00 00 00` and are now `03 00 00 00`. The lowest byte stands first. As a number that is `3`.

#### Step 33 of 48, line 50: `add [rbp-4], r8d`

*add the third number*

```text
(gdb) x/i $rip
=> 0x7ff65801145e <Show_Average.Show_Average_Add+6>:    add    DWORD PTR [rbp-0x4],r8d
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x5                5                    * rip    0x7ff658011462     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000000800000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x08    0x00    0x00    0x00
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291024 (in hex `0x5ffe50`). It calculates `rbp-0x4` and gets `0x5ffe4c`. The memory at `[rbp-4]` held `3`. `r8d` holds `5`. The processor calculates 3 + 5 = 8 and puts the result into the memory at `[rbp-4]`.
- **Registers:**  `rip` was `0x7ff65801145e` and is now `0x7ff658011462`. The instruction is 4 bytes long (`44 01 45 fc`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe4c` were `03 00 00 00` and are now `08 00 00 00`. The lowest byte stands first. As a number that is `8`.

#### Step 34 of 48, line 52: `mov eax, [rbp-4]`

*load the sum*

```text
(gdb) x/i $rip
=> 0x7ff658011462 <Show_Average.Show_Average_Divide>:    mov    eax,DWORD PTR [rbp-0x4]
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x08    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r8  0x5                5                    * rip    0x7ff658011465     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000000800000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/4xb 0x5ffe4c
0x5ffe4c:    0x08    0x00    0x00    0x00
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291024 (in hex `0x5ffe50`). It calculates `rbp-0x4` and gets `0x5ffe4c`. It copies 4 bytes from the memory at `[rbp-4]` into `eax`. The number is `8`. Before, `eax` held 19 (in hex `0x13`). That old number is gone now. The memory at `[rbp-4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x13` and is now `0x8`. `rip` was `0x7ff658011462` and is now `0x7ff658011465`. The instruction is 3 bytes long (`8b 45 fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe4c`: `08 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `8`.

#### Step 35 of 48, line 53: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff658011465 <Show_Average.Show_Average_Divide+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x5                5                    * rip    0x7ff658011467     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000000800000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `2`.
- **Registers:**  `rdx` was `0x2` and is now `0x0`. `rip` was `0x7ff658011465` and is now `0x7ff658011467`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 48, line 54: `mov ecx, 3`

*three numbers*

```text
(gdb) x/i $rip
=> 0x7ff658011467 <Show_Average.Show_Average_Divide+5>:    mov    ecx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x5                5                    * rip    0x7ff65801146c     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x3                3                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000000800000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `3` into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x3`. `rip` was `0x7ff658011467` and is now `0x7ff65801146c`. The instruction is 5 bytes long (`b9 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 48, line 55: `div ecx`

*eax is the average*

```text
(gdb) x/i $rip
=> 0x7ff65801146c <Show_Average.Show_Average_Divide+10>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x5                5                    * rip    0x7ff65801146e     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000000800000000
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 8. It is divided by `ecx`, which is 3. Division gives two results: 8 : 3 = 2, remainder 2. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x8` and is now `0x2`. `rdx` was `0x0` and is now `0x2`. `rip` was `0x7ff65801146c` and is now `0x7ff65801146e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 48, line 56: `mov [rbp-8], edx`

*keep the rest*

```text
(gdb) x/i $rip
=> 0x7ff65801146e <Show_Average.Show_Average_Divide+12>:    mov    DWORD PTR [rbp-0x8],edx
(gdb) x/4xb 0x5ffe48
0x5ffe48:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x5                5                    * rip    0x7ff658011471     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000000800000002
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/4xb 0x5ffe48
0x5ffe48:    0x02    0x00    0x00    0x00
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291024 (in hex `0x5ffe50`). It calculates `rbp-0x8` and gets `0x5ffe48`. It copies 4 bytes from `edx` into the memory at `[rbp-8]`. The number is `2`. Before, the memory at `[rbp-8]` held `0`. That old number is gone now. `edx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff65801146e` and is now `0x7ff658011471`. The instruction is 3 bytes long (`89 55 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe48` were `00 00 00 00` and are now `02 00 00 00`. The lowest byte stands first. As a number that is `2`.

#### Step 39 of 48, line 58: `mov edx, eax`

*load the average*

```text
(gdb) x/i $rip
=> 0x7ff658011471 <Show_Average.Show_Average_Show>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x5                5                    * rip    0x7ff658011473     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000000800000002
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `2`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff658011471` and is now `0x7ff658011473`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 48, line 59: `mov r8d, [rbp-8]`

*load the rest*

```text
(gdb) x/i $rip
=> 0x7ff658011473 <Show_Average.Show_Average_Show+2>:    mov    r8d,DWORD PTR [rbp-0x8]
(gdb) x/4xb 0x5ffe48
0x5ffe48:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                    * r8  0x2                2                    * rip    0x7ff658011477     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000000800000002
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/4xb 0x5ffe48
0x5ffe48:    0x02    0x00    0x00    0x00
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291024 (in hex `0x5ffe50`). It calculates `rbp-0x8` and gets `0x5ffe48`. It copies 4 bytes from the memory at `[rbp-8]` into `r8d`. The number is `2`. Before, `r8d` held `5`. That old number is gone now. The memory at `[rbp-8]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5` and is now `0x2`. `rip` was `0x7ff658011473` and is now `0x7ff658011477`. The instruction is 4 bytes long (`44 8b 45 f8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe48`: `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 41 of 48, line 60: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff658011477 <Show_Average.Show_Average_Show+6>:    lea    rcx,[rip+0x1b82]        # 0x7ff658013000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x2                2                    * rip    0x7ff65801147e     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff658013000     140696015155200        r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x0000000000000000    0x00000000007236f8
0x5ffe40:    0x0000000000000040    0x0000000800000002
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff658013000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x3` and is now `0x7ff658013000`. `rip` was `0x7ff658011477` and is now `0x7ff65801147e`. The instruction is 7 bytes long (`48 8d 0d 82 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 48, line 61: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff65801147e <Show_Average.Show_Average_Show+13>:    call   0x7ff658012600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x12               18                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff658011483     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000002
0x5ffe30:    0x0000000000000002    0x0000000000002042
0x5ffe40:    0x0000000000000040    0x0000000800000002
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 18 (in hex `0x12`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2` and is now `0x12`. `rcx` was `0x7ff658013000` and is now `0x5ffd70`. `rdx` was `0x2` and is now `0x10000`. `r8` was `0x2` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff65801147e` and is now `0x7ff658011483`. The instruction is 5 bytes long (`e8 7d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 48, line 63: `mov rsp, rbp`

*release the room*

```text
(gdb) x/i $rip
=> 0x7ff658011483 <Show_Average.Show_Average_Pop_Registers>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff658011486     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x5ffe50           0x5ffe50               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff658017048    0x00007ff6580114b6
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is 6291024 (in hex `0x5ffe50`). Before, `rsp` held `0x5ffe20`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe50`. `rip` was `0x7ff658011483` and is now `0x7ff658011486`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 44 of 48, line 64: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x7ff658011486 <Show_Average.Show_Average_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff658011487     <Show_Average.Show_…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
* rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6580114b6    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff658017040    0x0000000000000001
0x5ffe88:    0x00007ff6580110c9    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7ff658017048`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbp` was `0x5ffe50` and is now `0x7ff658017048`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff658011486` and is now `0x7ff658011487`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `48 70 01 58 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 48, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff658011487 <Show_Average.Show_Average_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6580114b6     <main.main_Pop_Regi…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6580114b6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff658011487` and is now `0x7ff6580114b6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `b6 14 01 58 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 48, line 87: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6580114b6 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6580114b8     <main.main_Pop_Regi…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff658017040
0x5ffe80:    0x0000000000000001    0x00007ff6580110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 18 (in hex `0x12`).
- **Registers:**  `rax` was `0x12` and is now `0x0`. `rip` was `0x7ff6580114b6` and is now `0x7ff6580114b8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 48, line 88: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6580114b8 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6580114bc     <main.main_Pop_Regi…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6580110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6580114c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff6580114b8` and is now `0x7ff6580114bc`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 48 of 48, line 89: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6580114bc <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6580110c9     <__tmainCRTStartup+…
  rbx 0x7ff658017040     140696015171648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff658017048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6580114c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/21xb 0x7ff658013000
0x7ff658013000 <__data_start__>:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x7ff658013008 <__data_start__+8>:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x7ff658013010 <__data_start__+16>:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6580110c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6580114bc` and is now `0x7ff6580110c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 01 58 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `chain.asm`: the source code

```nasm
;
; FILE: chain.asm
;
; DESCRIPTION:
; Follows the frames from function to function.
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
  db        "frame %d begins %lld bytes below "                 ; first part of the line
  db        "the first one", 10, 0                              ; second part of the line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Goes from its own frame back to the first one.
;
; @details At rbp lies the rbp of the caller. That makes a chain.
;
; @param   r12  rbp of the first frame
; @retval  None
;
Show_Chain:
.Show_Chain_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  push      rbx                                                 ; push rbx to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rbp                                            ; begin with this frame
  mov       r13d, 3                                             ; it is number 3
.Show_Chain_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       r8, r12                                             ; load the first frame
  sub       r8, rbx                                             ; how far below is this one?
  mov       edx, r13d                                           ; load its number
  call      printf                                              ; show both
  mov       rbx, [rbx]                                          ; go to the frame of the caller
  dec       r13d                                                ; it has a smaller number
  jnz       .Show_Chain_Next                                    ; repeat for all three
.Show_Chain_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller

;
; @brief   Only makes a frame with 32 bytes and calls on.
;
; @details The frame of Show_Chain will lie below it.
;
; @param   r12  rbp of the first frame
; @retval  None
;
Middle:
.Middle_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 32                                             ; make room
.Middle_Call:
  call      Show_Chain                                          ; show all frames
.Middle_Pop_Registers:
  leave                                                         ; release the room and pop rbp
  ret                                                           ; return to caller

;
; @brief   Makes the first frame.
;
; @details r12 keeps its rbp.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; make room, 48 bytes with r12
  mov       r12, rbp                                            ; keep the first frame
.main_Call:
  call      Middle                                              ; go one step deeper
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbp                                                 ; pop rbp from the stack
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
| 24       | `db "frame %d begins %lld bytes below "` | It writes text into memory. `db` means 1 byte for each letter. |
| 25       | `db "the first one", 10, 0`              | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 31       | `section .text`                          | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 41       | `Show_Chain:`                            | The function `Show_Chain` begins here. What it does: Goes from its own frame back to the first one. |
| 42       | `.Show_Chain_Push_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Push_Registers`. |
| 43       | `push rbp`                               | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 44       | `mov rbp, rsp`                           | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 45       | `push rbx`                               | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 46       | `push r13`                               | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `sub rsp, 32`                            | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 48       | `mov rbx, rbp`                           | It copies the number in `rbp` into `rbx`. `rbp` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 49       | `mov r13d, 3`                            | It puts the number 3 into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 50       | `.Show_Chain_Next:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Next`. |
| 51       | `lea rcx, [Text]`                        | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 52       | `mov r8, r12`                            | It copies the number in `r12` into `r8`. `r12` keeps its number, the old number in `r8` is gone. No flag changes. |
| 53       | `sub r8, rbx`                            | It subtracts the number in `rbx` from `r8` (8 bytes). The difference stays in `r8`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 54       | `mov edx, r13d`                          | It copies the number in `r13d` into `edx`. `r13d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 55       | `call printf`                            | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 56       | `mov rbx, [rbx]`                         | It goes to the memory at the address in `rbx`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 57       | `dec r13d`                               | It subtracts 1 from `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 58       | `jnz .Show_Chain_Next`                   | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Show_Chain_Next`. If no, it simply goes on with the next line. |
| 59       | `.Show_Chain_Pop_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Pop_Registers`. |
| 60       | `add rsp, 32`                            | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 61       | `pop r13`                                | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 62       | `pop rbx`                                | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 63       | `pop rbp`                                | It takes the top number from the stack and puts it into `rbp`, then `rsp` becomes 8 larger. No flag changes. |
| 64       | `ret`                                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 74       | `Middle:`                                | The function `Middle` begins here. What it does: Only makes a frame with 32 bytes and calls on. |
| 75       | `.Middle_Push_Registers:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Middle_Push_Registers`. |
| 76       | `push rbp`                               | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 77       | `mov rbp, rsp`                           | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 78       | `sub rsp, 32`                            | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 79       | `.Middle_Call:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Middle_Call`. |
| 80       | `call Show_Chain`                        | It calls the function `Show_Chain`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Chain`. When `Show_Chain` is done, its `ret` comes back to the next line. What `Show_Chain` does: Goes from its own frame back to the first one. |
| 81       | `.Middle_Pop_Registers:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Middle_Pop_Registers`. |
| 82       | `leave`                                  | It takes the frame down: `rsp` gets the number in `rbp`, and then the old `rbp` comes back from the stack. |
| 83       | `ret`                                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 93       | `main:`                                  | The function `main` begins here. What it does: Makes the first frame. |
| 94       | `.main_Push_Registers:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 95       | `push rbp`                               | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 96       | `mov rbp, rsp`                           | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 97       | `push r12`                               | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 98       | `sub rsp, 40`                            | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 99       | `mov r12, rbp`                           | It copies the number in `rbp` into `r12`. `rbp` keeps its number, the old number in `r12` is gone. No flag changes. |
| 100      | `.main_Call:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Call`. |
| 101      | `call Middle`                            | It calls the function `Middle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Middle`. When `Middle` is done, its `ret` comes back to the next line. What `Middle` does: Only makes a frame with 32 bytes and calls on. |
| 102      | `.main_Pop_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 103      | `xor eax, eax`                           | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 104      | `add rsp, 40`                            | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 105      | `pop r12`                                | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 106      | `pop rbp`                                | It takes the top number from the stack and puts it into `rbp`, then `rsp` becomes 8 larger. No flag changes. |
| 107      | `ret`                                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `chain` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK036
PS> nasm -f win64 chain.asm
PS> gcc chain.obj -o chain.exe
PS> gdb -q .\chain.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7b6331499 in main ()
(gdb) x/i $rip
=> 0x7ff7b6331499 <main>:    push   rbp
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 36 chain
```

#### Step 1 of 53, line 95: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b6331499 <main>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b633149a     <main+1>
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff7b6337048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7b6337048    0x00007ff7b63310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7b63314c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7b6337048` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7b6331499` and is now `0x7ff7b633149a`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `48 70 33 b6 f7 7f 00 00`. As a number that is `0x7ff7b6337048`.

#### Step 2 of 53, line 96: `mov rbp, rsp`

*the frame begins here*

```text
(gdb) x/i $rip
=> 0x7ff7b633149a <main+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b633149d     <main+4>
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
* rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7b6337048    0x00007ff7b63310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7b63314c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is 6291072 (in hex `0x5ffe80`). Before, `rbp` held `0x7ff7b6337048`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7ff7b6337048` and is now `0x5ffe80`. `rip` was `0x7ff7b633149a` and is now `0x7ff7b633149d`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 53, line 97: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b633149d <main+4>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b633149f     <main+6>
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7b6337048
0x5ffe88:    0x00007ff7b63310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7b63314c0    0x00000000005ffedc
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7b633149d` and is now `0x7ff7b633149f`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 53, line 98: `sub rsp, 40`

*make room, 48 bytes with r12*

```text
(gdb) x/i $rip
=> 0x7ff7b633149f <main+6>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b63314a3     <main+10>
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b6337040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b6337048    0x00007ff7b63310c9
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff7b633149f` and is now `0x7ff7b63314a3`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 53, line 99: `mov r12, rbp`

*keep the first frame*

```text
(gdb) x/i $rip
=> 0x7ff7b63314a3 <main+10>:    mov    r12,rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b63314a6     <main.main_Call>
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b6337040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b6337048    0x00007ff7b63310c9
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbp` into `r12`. The number is 6291072 (in hex `0x5ffe80`). Before, `r12` held `1`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0x5ffe80`. `rip` was `0x7ff7b63314a3` and is now `0x7ff7b63314a6`. The instruction is 3 bytes long (`49 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 53, line 101: `call Middle`

*go one step deeper*

```text
(gdb) x/i $rip
=> 0x7ff7b63314a6 <main.main_Call>:    call   0x7ff7b633148a <Middle.Middle_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b633148a     <Middle.Middle_Push…
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b63314ab    0x00007ff7b6337040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b6337048
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b63314ab`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Middle`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7b63314a6` and is now `0x7ff7b633148a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `ab 14 33 b6 f7 7f 00 00`. As a number that is `0x7ff7b63314ab`.

#### Step 7 of 53, line 76: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b633148a <Middle.Middle_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b633148b     <Middle.Middle_Push…
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000005ffe80    0x00007ff7b63314ab
0x5ffe50:    0x00007ff7b6337040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 6291072 (in hex `0x5ffe80`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff7b633148a` and is now `0x7ff7b633148b`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `80 fe 5f 00 00 00 00 00`. As a number that is 6291072 (in hex `0x5ffe80`).

#### Step 8 of 53, line 77: `mov rbp, rsp`

*the frame begins here*

```text
(gdb) x/i $rip
=> 0x7ff7b633148b <Middle.Middle_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b633148e     <Middle.Middle_Push…
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
* rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000005ffe80    0x00007ff7b63314ab
0x5ffe50:    0x00007ff7b6337040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is 6291008 (in hex `0x5ffe40`). Before, `rbp` held `0x5ffe80`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x5ffe80` and is now `0x5ffe40`. `rip` was `0x7ff7b633148b` and is now `0x7ff7b633148e`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 53, line 78: `sub rsp, 32`

*make room*

```text
(gdb) x/i $rip
=> 0x7ff7b633148e <Middle.Middle_Push_Registers+4>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b6331492     <Middle.Middle_Call>
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00000000005ffe80    0x00007ff7b63314ab
0x5ffe50:    0x00007ff7b6337040    0x0000000000000001
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff7b633148e` and is now `0x7ff7b6331492`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 10 of 53, line 80: `call Show_Chain`

*show all frames*

```text
(gdb) x/i $rip
=> 0x7ff7b6331492 <Middle.Middle_Call>:    call   0x7ff7b6331450 <Show_Chain.Show_Chain_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b6331450     <Show_Chain.Show_Ch…
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe18           0x5ffe18               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff7b6331497    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x00000000005ffe80
0x5ffe48:    0x00007ff7b63314ab    0x00007ff7b6337040
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b6331497`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Chain`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe18`. `rip` was `0x7ff7b6331492` and is now `0x7ff7b6331450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe18`, holds `97 14 33 b6 f7 7f 00 00`. As a number that is `0x7ff7b6331497`.

#### Step 11 of 53, line 43: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b6331450 <Show_Chain.Show_Chain_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b6331451     <Show_Chain.Show_Ch…
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00000000005ffe80    0x00007ff7b63314ab
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe18` becomes `0x5ffe10`. Then the number 6291008 (in hex `0x5ffe40`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe18` and is now `0x5ffe10`. `rip` was `0x7ff7b6331450` and is now `0x7ff7b6331451`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe10`, holds `40 fe 5f 00 00 00 00 00`. As a number that is 6291008 (in hex `0x5ffe40`).

#### Step 12 of 53, line 44: `mov rbp, rsp`

*the frame begins here*

```text
(gdb) x/i $rip
=> 0x7ff7b6331451 <Show_Chain.Show_Chain_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b6331454     <Show_Chain.Show_Ch…
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
* rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00000000005ffe80    0x00007ff7b63314ab
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is 6290960 (in hex `0x5ffe10`). Before, `rbp` held `0x5ffe40`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x5ffe40` and is now `0x5ffe10`. `rip` was `0x7ff7b6331451` and is now `0x7ff7b6331454`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 53, line 45: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b6331454 <Show_Chain.Show_Chain_Push_Registers+4>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b6331455     <Show_Chain.Show_Ch…
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe08           0x5ffe08               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe08:    0x00007ff7b6337040    0x00000000005ffe40
0x5ffe18:    0x00007ff7b6331497    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x00000000005ffe80
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe10` becomes `0x5ffe08`. Then the number `0x7ff7b6337040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe08`. `rip` was `0x7ff7b6331454` and is now `0x7ff7b6331455`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe08`, holds `40 70 33 b6 f7 7f 00 00`. As a number that is `0x7ff7b6337040`.

#### Step 14 of 53, line 46: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b6331455 <Show_Chain.Show_Chain_Push_Registers+5>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b6331457     <Show_Chain.Show_Ch…
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe08` becomes `0x5ffe00`. Then the number 7134960 (in hex `0x6cdef0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe08` and is now `0x5ffe00`. `rip` was `0x7ff7b6331455` and is now `0x7ff7b6331457`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe00`, holds `f0 de 6c 00 00 00 00 00`. As a number that is 7134960 (in hex `0x6cdef0`).

#### Step 15 of 53, line 47: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b6331457 <Show_Chain.Show_Chain_Push_Registers+7>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b633145b     <Show_Chain.Show_Ch…
  rbx 0x7ff7b6337040     140701890474048        r9  0x6d36f8           7157496                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006cde70    0x0000000000000000
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `rsp` held 6290944 (in hex `0x5ffe00`). The processor calculates 6290944 − 32 = 6290912 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffde0`. `rip` was `0x7ff7b6331457` and is now `0x7ff7b633145b`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 16 of 53, line 48: `mov rbx, rbp`

*begin with this frame*

```text
(gdb) x/i $rip
=> 0x7ff7b633145b <Show_Chain.Show_Chain_Push_Registers+11>:    mov    rbx,rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b633145e     <Show_Chain.Show_Ch…
* rbx 0x5ffe10           6290960                r9  0x6d36f8           7157496                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006cde70    0x0000000000000000
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbp` into `rbx`. The number is 6290960 (in hex `0x5ffe10`). Before, `rbx` held `0x7ff7b6337040`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff7b6337040` and is now `0x5ffe10`. `rip` was `0x7ff7b633145b` and is now `0x7ff7b633145e`. The instruction is 3 bytes long (`48 89 eb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 53, line 49: `mov r13d, 3`

*it is number 3*

```text
(gdb) x/i $rip
=> 0x7ff7b633145e <Show_Chain.Show_Chain_Push_Registers+14>:    mov    r13d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b6331464     <Show_Chain.Show_Ch…
  rbx 0x5ffe10           6290960                r9  0x6d36f8           7157496                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                   * r13 0x3                3                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006cde70    0x0000000000000000
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It puts the number `3` into `r13d`. That fills 4 bytes. Before, `r13d` held `0x6cdef0`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x6cdef0` and is now `0x3`. `rip` was `0x7ff7b633145e` and is now `0x7ff7b6331464`. The instruction is 6 bytes long (`41 bd 03 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 53, line 51: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7b6331464 <Show_Chain.Show_Chain_Next>:    lea    rcx,[rip+0x1b95]        # 0x7ff7b6333000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x6d71e0           7172576              * rip    0x7ff7b633146b     <Show_Chain.Show_Ch…
  rbx 0x5ffe10           6290960                r9  0x6d36f8           7157496                eflags 0x202              [ IF ]
* rcx 0x7ff7b6333000     140701890457600        r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006cde70    0x0000000000000000
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b6333000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7b6333000`. `rip` was `0x7ff7b6331464` and is now `0x7ff7b633146b`. The instruction is 7 bytes long (`48 8d 0d 95 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 53, line 52: `mov r8, r12`

*load the first frame*

```text
(gdb) x/i $rip
=> 0x7ff7b633146b <Show_Chain.Show_Chain_Next+7>:    mov    r8,r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352      * r8  0x5ffe80           6291072              * rip    0x7ff7b633146e     <Show_Chain.Show_Ch…
  rbx 0x5ffe10           6290960                r9  0x6d36f8           7157496                eflags 0x202              [ IF ]
  rcx 0x7ff7b6333000     140701890457600        r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006cde70    0x0000000000000000
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `r8`. The number is 6291072 (in hex `0x5ffe80`). Before, `r8` held `0x6d71e0`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x6d71e0` and is now `0x5ffe80`. `rip` was `0x7ff7b633146b` and is now `0x7ff7b633146e`. The instruction is 3 bytes long (`4d 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 19 of the 53 steps of `chain`.** You find all of them in the extra book [26-frames.pdf](../textbook/steps/26-frames.pdf).

The other steps follow in [Week 37a](../WEEK037/WEEK037a.md).

---

## More Programs

The extra book [26-frames.pdf](../textbook/steps/26-frames.pdf) shows the steps of the other programs of this chapter, too: `broken` (8), `fixed` (8), `gaps` (10), `order` (8), `route` (22), `swap` (16), `trace` (8).

[Back to Week 36](WEEK036.md)
