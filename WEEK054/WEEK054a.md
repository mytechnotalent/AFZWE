# Week 54a: Every Line and Every Step in GDB

This is the second notebook of [Week 54](WEEK054.md), *Files: Reading, Writing and Your Own Hex Viewer*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `write.asm`: the source code

```nasm
;
; FILE: write.asm
;
; DESCRIPTION:
; Writes a number into a file and reads it again.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fwrite                                                   ; writes bytes into a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "score.dat", 0                                      ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Score:
  dd        4250                                                ; number to keep
Text:
  db        "%d bytes read, score %d", 10, 0                    ; line for the result
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes, closes, opens and reads.
;
; @details The number is cleared in between. So it must come from the file.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Write]                                   ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Score]                                        ; place 1: address in memory
  mov       edx, 4                                              ; place 2: bytes of one thing
  mov       r8d, 1                                              ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write the number
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  mov       dword [Score], 0                                    ; forget the number
.main_Read:
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Score]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, 4                                              ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read four bytes
  mov       r12d, eax                                           ; keep how many it were
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r12d                                           ; load the count
  mov       r8d, [Score]                                        ; load the number
  call      printf                                              ; show it
  jmp       .main_Pop_Registers                                 ; done
.main_No_File:
  lea       rcx, [Text_No]                                      ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                              | **What it does**                                             |
| -------- | ------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                         | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern fclose`                       | `fclose` is not in this file. The linker finds it in a library. |
| 15       | `extern fopen`                        | `fopen` is not in this file. The linker finds it in a library. |
| 16       | `extern fread`                        | `fread` is not in this file. The linker finds it in a library. |
| 17       | `extern fwrite`                       | `fwrite` is not in this file. The linker finds it in a library. |
| 18       | `extern printf`                       | `printf` is not in this file. The linker finds it in a library. |
| 20       | `global main`                         | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 26       | `section .data`                       | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Name_File:`                          | A name for the memory that follows. In the code, `Name_File` is the address of its first byte, and `[Name_File]` is what lies there. |
| 28       | `db "score.dat", 0`                   | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 29       | `Mode_Write:`                         | A name for the memory that follows. In the code, `Mode_Write` is the address of its first byte, and `[Mode_Write]` is what lies there. |
| 30       | `db "wb", 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Mode_Read:`                          | A name for the memory that follows. In the code, `Mode_Read` is the address of its first byte, and `[Mode_Read]` is what lies there. |
| 32       | `db "rb", 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Score:`                              | A name for the memory that follows. In the code, `Score` is the address of its first byte, and `[Score]` is what lies there. |
| 34       | `dd 4250`                             | It writes a number into memory. `dd` means 4 bytes for each number. |
| 35       | `Text:`                               | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 36       | `db "%d bytes read, score %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `Text_No:`                            | A name for the memory that follows. In the code, `Text_No` is the address of its first byte, and `[Text_No]` is what lies there. |
| 38       | `db "There is no such file.", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 44       | `section .text`                       | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 54       | `main:`                               | The function `main` begins here. What it does: Writes, closes, opens and reads. |
| 55       | `.main_Push_Registers:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 56       | `push rbx`                            | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 57       | `push r12`                            | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `sub rsp, 40`                         | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 59       | `lea rcx, [Name_File]`                | It works out the address of `Name_File` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `lea rdx, [Mode_Write]`               | It works out the address of `Mode_Write` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `call fopen`                          | It calls the function `fopen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fopen`. When `fopen` is done, its `ret` comes back to the next line. What `fopen` does: opens a file. |
| 62       | `cmp rax, 0`                          | It compares the number in `rax` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 63       | `je .main_No_File`                    | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_No_File`. If no, it simply goes on with the next line. |
| 64       | `mov rbx, rax`                        | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 65       | `lea rcx, [Score]`                    | It works out the address of `Score` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `mov edx, 4`                          | It puts the number 4 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 67       | `mov r8d, 1`                          | It puts the number 1 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 68       | `mov r9, rbx`                         | It copies the number in `rbx` into `r9`. `rbx` keeps its number, the old number in `r9` is gone. No flag changes. |
| 69       | `call fwrite`                         | It calls the function `fwrite`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fwrite`. When `fwrite` is done, its `ret` comes back to the next line. What `fwrite` does: writes bytes into a file. |
| 70       | `mov rcx, rbx`                        | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 71       | `call fclose`                         | It calls the function `fclose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fclose`. When `fclose` is done, its `ret` comes back to the next line. What `fclose` does: closes a file. |
| 72       | `mov dword [Score], 0`                | It copies the number 0 into the memory at the place that is called `Score` (4 bytes). The old number there is gone. No flag changes. |
| 73       | `.main_Read:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Read`. |
| 74       | `lea rcx, [Name_File]`                | It works out the address of `Name_File` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 75       | `lea rdx, [Mode_Read]`                | It works out the address of `Mode_Read` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 76       | `call fopen`                          | It calls the function `fopen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fopen`. When `fopen` is done, its `ret` comes back to the next line. What `fopen` does: opens a file. |
| 77       | `cmp rax, 0`                          | It compares the number in `rax` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 78       | `je .main_No_File`                    | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_No_File`. If no, it simply goes on with the next line. |
| 79       | `mov rbx, rax`                        | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 80       | `lea rcx, [Score]`                    | It works out the address of `Score` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `mov edx, 1`                          | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 82       | `mov r8d, 4`                          | It puts the number 4 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 83       | `mov r9, rbx`                         | It copies the number in `rbx` into `r9`. `rbx` keeps its number, the old number in `r9` is gone. No flag changes. |
| 84       | `call fread`                          | It calls the function `fread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fread`. When `fread` is done, its `ret` comes back to the next line. What `fread` does: reads bytes from a file. |
| 85       | `mov r12d, eax`                       | It copies the number in `eax` into `r12d`. `eax` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 86       | `mov rcx, rbx`                        | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 87       | `call fclose`                         | It calls the function `fclose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fclose`. When `fclose` is done, its `ret` comes back to the next line. What `fclose` does: closes a file. |
| 88       | `lea rcx, [Text]`                     | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 89       | `mov edx, r12d`                       | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 90       | `mov r8d, [Score]`                    | It goes to the memory at the place that is called `Score`, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 91       | `call printf`                         | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 92       | `jmp .main_Pop_Registers`             | It jumps to `.main_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 93       | `.main_No_File:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_No_File`. |
| 94       | `lea rcx, [Text_No]`                  | It works out the address of `Text_No` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 95       | `call printf`                         | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 96       | `.main_Pop_Registers:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 97       | `xor eax, eax`                        | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 98       | `add rsp, 40`                         | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 99       | `pop r12`                             | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 100      | `pop rbx`                             | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 101      | `ret`                                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `write` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK054
PS> nasm -f win64 write.asm
PS> gcc write.obj -o write.exe
PS> gdb -q .\write.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff65ad91450 in main ()
(gdb) x/i $rip
=> 0x7ff65ad91450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 54 write
```

#### Step 1 of 44, line 56: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff65ad91450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff65ad97170     140696062882160        r8  0xfbe10            1031696              * rip    0x7ff65ad91451     <main+1>
  rbx 0x7ff65ad97040     140696062881856        r9  0xfd058            1036376                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x486938fe1187     79616764940679         cs     0x33               51
  rdx 0xfbdc0            1031616                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff65ad91520
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff65ad97040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff65ad91450` and is now `0x7ff65ad91451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 d9 5a f6 7f 00 00`. As a number that is `0x7ff65ad97040`.

#### Step 2 of 44, line 57: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff65ad91451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff65ad97170     140696062882160        r8  0xfbe10            1031696              * rip    0x7ff65ad91453     <main+3>
  rbx 0x7ff65ad97040     140696062881856        r9  0xfd058            1036376                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x486938fe1187     79616764940679         cs     0x33               51
  rdx 0xfbdc0            1031616                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff65ad97040
0x5ffe88:    0x00007ff65ad910c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff65ad91520    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff65ad91451` and is now `0x7ff65ad91453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 44, line 58: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff65ad91453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff65ad97170     140696062882160        r8  0xfbe10            1031696              * rip    0x7ff65ad91457     <main+7>
  rbx 0x7ff65ad97040     140696062881856        r9  0xfd058            1036376                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x486938fe1187     79616764940679         cs     0x33               51
  rdx 0xfbdc0            1031616                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff65ad97040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff65ad91453` and is now `0x7ff65ad91457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 44, line 59: `lea rcx, [Name_File]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff65ad91457 <main+7>:    lea    rcx,[rip+0x1ba2]        # 0x7ff65ad93000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff65ad97170     140696062882160        r8  0xfbe10            1031696              * rip    0x7ff65ad9145e     <main+14>
  rbx 0x7ff65ad97040     140696062881856        r9  0xfd058            1036376                eflags 0x206              [ PF IF ]
* rcx 0x7ff65ad93000     140696062865408        r10 0x486938fe1187     79616764940679         cs     0x33               51
  rdx 0xfbdc0            1031616                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff65ad97040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65ad93000` goes into `rcx`. This is the address of `Name_File`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff65ad93000`. `rip` was `0x7ff65ad91457` and is now `0x7ff65ad9145e`. The instruction is 7 bytes long (`48 8d 0d a2 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 44, line 60: `lea rdx, [Mode_Write]`

*load address of the way*

```text
(gdb) x/i $rip
=> 0x7ff65ad9145e <main+14>:    lea    rdx,[rip+0x1ba5]        # 0x7ff65ad9300a <Mode_Write>
(gdb) stepi
(gdb) info registers
  rax 0x7ff65ad97170     140696062882160        r8  0xfbe10            1031696              * rip    0x7ff65ad91465     <main+21>
  rbx 0x7ff65ad97040     140696062881856        r9  0xfd058            1036376                eflags 0x206              [ PF IF ]
  rcx 0x7ff65ad93000     140696062865408        r10 0x486938fe1187     79616764940679         cs     0x33               51
* rdx 0x7ff65ad9300a     140696062865418        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff65ad97040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65ad9300a` goes into `rdx`. This is the address of `Mode_Write`.
- **Registers:**  `rdx` was `0xfbdc0` and is now `0x7ff65ad9300a`. `rip` was `0x7ff65ad9145e` and is now `0x7ff65ad91465`. The instruction is 7 bytes long (`48 8d 15 a5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 44, line 61: `call fopen`

*open the file*

```text
(gdb) x/i $rip
=> 0x7ff65ad91465 <main+21>:    call   0x7ff65ad927f8 <fopen>
(gdb) nexti
(gdb) info registers
* rax 0xfd180            1036672              * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad9146a     <main+26>
  rbx 0x7ff65ad97040     140696062881856      * r9  0xf88e0            1018080                eflags 0x206              [ PF IF ]
* rcx 0x1                1                    * r10 0xf0000            983040                 cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad97040
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It calls a function that we did not write: `fopen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 1036672 (in hex `0xfd180`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff65ad97170` and is now `0xfd180`. `rcx` was `0x7ff65ad93000` and is now `0x1`. `rdx` was `0x7ff65ad9300a` and is now `0x10000`. `r8` was `0xfbe10` and is now `0x7ffffffffffffffc`. `r9` was `0xfd058` and is now `0xf88e0`. `r10` was `0x486938fe1187` and is now `0xf0000`. `r11` was `0x5ffe88` and is now `0x5ffd20`. `rip` was `0x7ff65ad91465` and is now `0x7ff65ad9146a`. The instruction is 5 bytes long (`e8 8e 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 44, line 62: `cmp rax, 0`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff65ad9146a <main+26>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad9146e     <main+30>
  rbx 0x7ff65ad97040     140696062881856        r9  0xf88e0            1018080              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf0000            983040                 cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad97040
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** `cmp` compares `rax`, which holds 1036672 (in hex `0xfd180`), with the number `0`. Secretly it subtracts: 1036672 − 0 = 1036672. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff65ad9146a` and is now `0x7ff65ad9146e`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 44, line 63: `je .main_No_File`

*no, say it*

```text
(gdb) x/i $rip
=> 0x7ff65ad9146e <main+30>:    je     0x7ff65ad914fc <main.main_No_File>
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad91474     <main+36>
  rbx 0x7ff65ad97040     140696062881856        r9  0xf88e0            1018080                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf0000            983040                 cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad97040
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff65ad9146e` and is now `0x7ff65ad91474`. The instruction is 6 bytes long (`0f 84 88 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 44, line 64: `mov rbx, rax`

*keep the file*

```text
(gdb) x/i $rip
=> 0x7ff65ad91474 <main+36>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad91477     <main+39>
* rbx 0xfd180            1036672                r9  0xf88e0            1018080                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf0000            983040                 cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad97040
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 1036672 (in hex `0xfd180`). Before, `rbx` held `0x7ff65ad97040`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff65ad97040` and is now `0xfd180`. `rip` was `0x7ff65ad91474` and is now `0x7ff65ad91477`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 44, line 65: `lea rcx, [Score]`

*place 1: address in memory*

```text
(gdb) x/i $rip
=> 0x7ff65ad91477 <main+39>:    lea    rcx,[rip+0x1b92]        # 0x7ff65ad93010 <Score>
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad9147e     <main+46>
  rbx 0xfd180            1036672                r9  0xf88e0            1018080                eflags 0x202              [ IF ]
* rcx 0x7ff65ad93010     140696062865424        r10 0xf0000            983040                 cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad97040
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65ad93010` goes into `rcx`. This is the address of `Score`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff65ad93010`. `rip` was `0x7ff65ad91477` and is now `0x7ff65ad9147e`. The instruction is 7 bytes long (`48 8d 0d 92 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 44, line 66: `mov edx, 4`

*place 2: bytes of one thing*

```text
(gdb) x/i $rip
=> 0x7ff65ad9147e <main+46>:    mov    edx,0x4
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad91483     <main+51>
  rbx 0xfd180            1036672                r9  0xf88e0            1018080                eflags 0x202              [ IF ]
  rcx 0x7ff65ad93010     140696062865424        r10 0xf0000            983040                 cs     0x33               51
* rdx 0x4                4                      r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad97040
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It puts the number `4` into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x4`. `rip` was `0x7ff65ad9147e` and is now `0x7ff65ad91483`. The instruction is 5 bytes long (`ba 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 44, line 67: `mov r8d, 1`

*place 3: how many things*

```text
(gdb) x/i $rip
=> 0x7ff65ad91483 <main+51>:    mov    r8d,0x1
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672              * r8  0x1                1                    * rip    0x7ff65ad91489     <main+57>
  rbx 0xfd180            1036672                r9  0xf88e0            1018080                eflags 0x202              [ IF ]
  rcx 0x7ff65ad93010     140696062865424        r10 0xf0000            983040                 cs     0x33               51
  rdx 0x4                4                      r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad97040
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It puts the number `1` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1`. `rip` was `0x7ff65ad91483` and is now `0x7ff65ad91489`. The instruction is 6 bytes long (`41 b8 01 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 44, line 68: `mov r9, rbx`

*place 4: the file*

```text
(gdb) x/i $rip
=> 0x7ff65ad91489 <main+57>:    mov    r9,rbx
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672                r8  0x1                1                    * rip    0x7ff65ad9148c     <main+60>
  rbx 0xfd180            1036672              * r9  0xfd180            1036672                eflags 0x202              [ IF ]
  rcx 0x7ff65ad93010     140696062865424        r10 0xf0000            983040                 cs     0x33               51
  rdx 0x4                4                      r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad97040
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It copies 8 bytes from `rbx` into `r9`. The number is 1036672 (in hex `0xfd180`). Before, `r9` held `0xf88e0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0xf88e0` and is now `0xfd180`. `rip` was `0x7ff65ad91489` and is now `0x7ff65ad9148c`. The instruction is 3 bytes long (`49 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 44, line 69: `call fwrite`

*write the number*

```text
(gdb) x/i $rip
=> 0x7ff65ad9148c <main+60>:    call   0x7ff65ad92808 <fwrite>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad91491     <main+65>
  rbx 0xfd180            1036672              * r9  0x7ffd15f9e36f     140724972151663        eflags 0x202              [ IF ]
* rcx 0x5ffdc0           6290880              * r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x10000            65536                * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad93010
0x5ffe60:    0x0000000000000004    0x0000000000000001
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It calls a function that we did not write: `fwrite`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xfd180` and is now `0x1`. `rcx` was `0x7ff65ad93010` and is now `0x5ffdc0`. `rdx` was `0x4` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0xfd180` and is now `0x7ffd15f9e36f`. `r10` was `0xf0000` and is now `0x7ffd15eb0000`. `r11` was `0x5ffd20` and is now `0x1`. `rip` was `0x7ff65ad9148c` and is now `0x7ff65ad91491`. The instruction is 5 bytes long (`e8 77 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 44, line 70: `mov rcx, rbx`

*load the file*

```text
(gdb) x/i $rip
=> 0x7ff65ad91491 <main+65>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad91494     <main+68>
  rbx 0xfd180            1036672                r9  0x7ffd15f9e36f     140724972151663        eflags 0x202              [ IF ]
* rcx 0xfd180            1036672                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad93010
0x5ffe60:    0x0000000000000004    0x0000000000000001
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 1036672 (in hex `0xfd180`). Before, `rcx` held `0x5ffdc0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0xfd180`. `rip` was `0x7ff65ad91491` and is now `0x7ff65ad91494`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 44, line 71: `call fclose`

*close it*

```text
(gdb) x/i $rip
=> 0x7ff65ad91494 <main+68>:    call   0x7ff65ad927f0 <fclose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad91499     <main+73>
  rbx 0xfd180            1036672              * r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x5ffe00           6290944              * r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad93010
0x5ffe60:    0x0000000000000004    0x0000000000000001
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It calls a function that we did not write: `fclose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0xfd180` and is now `0x5ffe00`. `r9` was `0x7ffd15f9e36f` and is now `0x0`. `r10` was `0x7ffd15eb0000` and is now `0x0`. `r11` was `0x1` and is now `0x246`. `rip` was `0x7ff65ad91494` and is now `0x7ff65ad91499`. The instruction is 5 bytes long (`e8 57 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 44, line 72: `mov dword [Score], 0`

*forget the number*

```text
(gdb) x/i $rip
=> 0x7ff65ad91499 <main+73>:    mov    DWORD PTR [rip+0x1b6d],0x0        # 0x7ff65ad93010 <Score>
(gdb) x/4xb 0x7ff65ad93010
0x7ff65ad93010 <Score>:    0x9a    0x10    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914a3     <main.main_Read>
  rbx 0xfd180            1036672                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffe00           6290944                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad93010
0x5ffe60:    0x0000000000000004    0x0000000000000001
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
(gdb) x/4xb 0x7ff65ad93010
0x7ff65ad93010 <Score>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff65ad93010`. That is the place that we call `Score`. It puts the number `0` into the memory at `[Score]`. That fills 4 bytes. Before, the memory at `[Score]` held 4250 (in hex `0x109a`). That old number is gone now.
- **Registers:**  `rip` was `0x7ff65ad91499` and is now `0x7ff65ad914a3`. The instruction is 10 bytes long (`c7 05 6d 1b 00 00 00 00 00 00`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff65ad93010` (`Score`) were `9a 10 00 00` and are now `00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 18 of 44, line 74: `lea rcx, [Name_File]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff65ad914a3 <main.main_Read>:    lea    rcx,[rip+0x1b56]        # 0x7ff65ad93000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914aa     <main.main_Read+7>
  rbx 0xfd180            1036672                r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff65ad93000     140696062865408        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad93010
0x5ffe60:    0x0000000000000004    0x0000000000000001
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65ad93000` goes into `rcx`. This is the address of `Name_File`.
- **Registers:**  `rcx` was `0x5ffe00` and is now `0x7ff65ad93000`. `rip` was `0x7ff65ad914a3` and is now `0x7ff65ad914aa`. The instruction is 7 bytes long (`48 8d 0d 56 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 44, line 75: `lea rdx, [Mode_Read]`

*load address of the way*

```text
(gdb) x/i $rip
=> 0x7ff65ad914aa <main.main_Read+7>:    lea    rdx,[rip+0x1b5c]        # 0x7ff65ad9300d <Mode_Read>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914b1     <main.main_Read+14>
  rbx 0xfd180            1036672                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff65ad93000     140696062865408        r10 0x0                0                      cs     0x33               51
* rdx 0x7ff65ad9300d     140696062865421        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00007ff65ad93010
0x5ffe60:    0x0000000000000004    0x0000000000000001
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65ad9300d` goes into `rdx`. This is the address of `Mode_Read`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff65ad9300d`. `rip` was `0x7ff65ad914aa` and is now `0x7ff65ad914b1`. The instruction is 7 bytes long (`48 8d 15 5c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 44, line 76: `call fopen`

*open the file*

```text
(gdb) x/i $rip
=> 0x7ff65ad914b1 <main.main_Read+14>:    call   0x7ff65ad927f8 <fopen>
(gdb) nexti
(gdb) info registers
* rax 0xfd180            1036672                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914b6     <main.main_Read+19>
  rbx 0xfd180            1036672              * r9  0xf88e0            1018080              * eflags 0x206              [ PF IF ]
* rcx 0x1                1                    * r10 0xf0000            983040                 cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It calls a function that we did not write: `fopen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 1036672 (in hex `0xfd180`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xfd180`. `rcx` was `0x7ff65ad93000` and is now `0x1`. `rdx` was `0x7ff65ad9300d` and is now `0x10000`. `r9` was `0x0` and is now `0xf88e0`. `r10` was `0x0` and is now `0xf0000`. `r11` was `0x246` and is now `0x5ffd20`. `rip` was `0x7ff65ad914b1` and is now `0x7ff65ad914b6`. The instruction is 5 bytes long (`e8 42 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 44, line 77: `cmp rax, 0`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff65ad914b6 <main.main_Read+19>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914ba     <main.main_Read+23>
  rbx 0xfd180            1036672                r9  0xf88e0            1018080              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf0000            983040                 cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** `cmp` compares `rax`, which holds 1036672 (in hex `0xfd180`), with the number `0`. Secretly it subtracts: 1036672 − 0 = 1036672. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff65ad914b6` and is now `0x7ff65ad914ba`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 44, line 78: `je .main_No_File`

*no, say it*

```text
(gdb) x/i $rip
=> 0x7ff65ad914ba <main.main_Read+23>:    je     0x7ff65ad914fc <main.main_No_File>
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914bc     <main.main_Read+25>
  rbx 0xfd180            1036672                r9  0xf88e0            1018080                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf0000            983040                 cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff65ad914ba` and is now `0x7ff65ad914bc`. The instruction is 2 bytes long (`74 40`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 44, line 79: `mov rbx, rax`

*keep the file*

```text
(gdb) x/i $rip
=> 0x7ff65ad914bc <main.main_Read+25>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914bf     <main.main_Read+28>
  rbx 0xfd180            1036672                r9  0xf88e0            1018080                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf0000            983040                 cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 1036672 (in hex `0xfd180`). The same number was already there, so nothing looks different, but the copy did happen. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff65ad914bc` and is now `0x7ff65ad914bf`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 44, line 80: `lea rcx, [Score]`

*place 1: address in memory*

```text
(gdb) x/i $rip
=> 0x7ff65ad914bf <main.main_Read+28>:    lea    rcx,[rip+0x1b4a]        # 0x7ff65ad93010 <Score>
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914c6     <main.main_Read+35>
  rbx 0xfd180            1036672                r9  0xf88e0            1018080                eflags 0x202              [ IF ]
* rcx 0x7ff65ad93010     140696062865424        r10 0xf0000            983040                 cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65ad93010` goes into `rcx`. This is the address of `Score`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff65ad93010`. `rip` was `0x7ff65ad914bf` and is now `0x7ff65ad914c6`. The instruction is 7 bytes long (`48 8d 0d 4a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 44, line 81: `mov edx, 1`

*place 2: bytes of one thing*

```text
(gdb) x/i $rip
=> 0x7ff65ad914c6 <main.main_Read+35>:    mov    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914cb     <main.main_Read+40>
  rbx 0xfd180            1036672                r9  0xf88e0            1018080                eflags 0x202              [ IF ]
  rcx 0x7ff65ad93010     140696062865424        r10 0xf0000            983040                 cs     0x33               51
* rdx 0x1                1                      r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It puts the number `1` into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff65ad914c6` and is now `0x7ff65ad914cb`. The instruction is 5 bytes long (`ba 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 44, line 82: `mov r8d, 4`

*place 3: how many things*

```text
(gdb) x/i $rip
=> 0x7ff65ad914cb <main.main_Read+40>:    mov    r8d,0x4
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672              * r8  0x4                4                    * rip    0x7ff65ad914d1     <main.main_Read+46>
  rbx 0xfd180            1036672                r9  0xf88e0            1018080                eflags 0x202              [ IF ]
  rcx 0x7ff65ad93010     140696062865424        r10 0xf0000            983040                 cs     0x33               51
  rdx 0x1                1                      r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It puts the number `4` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4`. `rip` was `0x7ff65ad914cb` and is now `0x7ff65ad914d1`. The instruction is 6 bytes long (`41 b8 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 44, line 83: `mov r9, rbx`

*place 4: the file*

```text
(gdb) x/i $rip
=> 0x7ff65ad914d1 <main.main_Read+46>:    mov    r9,rbx
(gdb) stepi
(gdb) info registers
  rax 0xfd180            1036672                r8  0x4                4                    * rip    0x7ff65ad914d4     <main.main_Read+49>
  rbx 0xfd180            1036672              * r9  0xfd180            1036672                eflags 0x202              [ IF ]
  rcx 0x7ff65ad93010     140696062865424        r10 0xf0000            983040                 cs     0x33               51
  rdx 0x1                1                      r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It copies 8 bytes from `rbx` into `r9`. The number is 1036672 (in hex `0xfd180`). Before, `r9` held `0xf88e0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0xf88e0` and is now `0xfd180`. `rip` was `0x7ff65ad914d1` and is now `0x7ff65ad914d4`. The instruction is 3 bytes long (`49 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 44, line 84: `call fread`

*read four bytes*

```text
(gdb) x/i $rip
=> 0x7ff65ad914d4 <main.main_Read+49>:    call   0x7ff65ad92800 <fread>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914d9     <main.main_Read+54>
  rbx 0xfd180            1036672              * r9  0x7ffd15f9e36f     140724972151663      * eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x10000            65536                * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It calls a function that we did not write: `fread`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xfd180` and is now `0x4`. `rcx` was `0x7ff65ad93010` and is now `0x0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x4` and is now `0x7ffffffffffffffc`. `r9` was `0xfd180` and is now `0x7ffd15f9e36f`. `r10` was `0xf0000` and is now `0x7ffd15eb0000`. `r11` was `0x5ffd20` and is now `0x246`. `rip` was `0x7ff65ad914d4` and is now `0x7ff65ad914d9`. The instruction is 5 bytes long (`e8 27 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 44, line 85: `mov r12d, eax`

*keep how many it were*

```text
(gdb) x/i $rip
=> 0x7ff65ad914d9 <main.main_Read+54>:    mov    r12d,eax
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914dc     <main.main_Read+57>
  rbx 0xfd180            1036672                r9  0x7ffd15f9e36f     140724972151663        eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It copies 4 bytes from `eax` into `r12d`. The number is `4`. Before, `r12d` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x4`. `rip` was `0x7ff65ad914d9` and is now `0x7ff65ad914dc`. The instruction is 3 bytes long (`41 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 44, line 86: `mov rcx, rbx`

*load the file*

```text
(gdb) x/i $rip
=> 0x7ff65ad914dc <main.main_Read+57>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914df     <main.main_Read+60>
  rbx 0xfd180            1036672                r9  0x7ffd15f9e36f     140724972151663        eflags 0x206              [ PF IF ]
* rcx 0xfd180            1036672                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 1036672 (in hex `0xfd180`). Before, `rcx` held `0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x0` and is now `0xfd180`. `rip` was `0x7ff65ad914dc` and is now `0x7ff65ad914df`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 44, line 87: `call fclose`

*close it*

```text
(gdb) x/i $rip
=> 0x7ff65ad914df <main.main_Read+60>:    call   0x7ff65ad927f0 <fclose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914e4     <main.main_Read+65>
  rbx 0xfd180            1036672              * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x5ffe00           6290944              * r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It calls a function that we did not write: `fclose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x4` and is now `0x0`. `rcx` was `0xfd180` and is now `0x5ffe00`. `r9` was `0x7ffd15f9e36f` and is now `0x0`. `r10` was `0x7ffd15eb0000` and is now `0x0`. `rip` was `0x7ff65ad914df` and is now `0x7ff65ad914e4`. The instruction is 5 bytes long (`e8 0c 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 44, line 88: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff65ad914e4 <main.main_Read+65>:    lea    rcx,[rip+0x1b29]        # 0x7ff65ad93014 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914eb     <main.main_Read+72>
  rbx 0xfd180            1036672                r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff65ad93014     140696062865428        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65ad93014` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffe00` and is now `0x7ff65ad93014`. `rip` was `0x7ff65ad914e4` and is now `0x7ff65ad914eb`. The instruction is 7 bytes long (`48 8d 0d 29 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 44, line 89: `mov edx, r12d`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff65ad914eb <main.main_Read+72>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914ee     <main.main_Read+75>
  rbx 0xfd180            1036672                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff65ad93014     140696062865428        r10 0x0                0                      cs     0x33               51
* rdx 0x4                4                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `4`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x4`. `rip` was `0x7ff65ad914eb` and is now `0x7ff65ad914ee`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 44, line 90: `mov r8d, [Score]`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff65ad914ee <main.main_Read+75>:    mov    r8d,DWORD PTR [rip+0x1b1b]        # 0x7ff65ad93010 <Score>
(gdb) x/4xb 0x7ff65ad93010
0x7ff65ad93010 <Score>:    0x9a    0x10    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x109a             4250                 * rip    0x7ff65ad914f5     <main.main_Read+82>
  rbx 0xfd180            1036672                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff65ad93014     140696062865428        r10 0x0                0                      cs     0x33               51
  rdx 0x4                4                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x00000000000fd180
0x5ffe60:    0x0000000000000001    0x00000000000fd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
(gdb) x/4xb 0x7ff65ad93010
0x7ff65ad93010 <Score>:    0x9a    0x10    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff65ad93010`. That is the place that we call `Score`. It copies 4 bytes from the memory at `[Score]` into `r8d`. The number is 4250 (in hex `0x109a`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[Score]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x109a`. `rip` was `0x7ff65ad914ee` and is now `0x7ff65ad914f5`. The instruction is 7 bytes long (`44 8b 05 1b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff65ad93010` (`Score`): `9a 10 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 4250 (in hex `0x109a`).

#### Step 35 of 44, line 91: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff65ad914f5 <main.main_Read+82>:    call   0x7ff65ad92660 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x19               25                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914fa     <main.main_Read+87>
  rbx 0xfd180            1036672              * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x0000000000000004
0x5ffe60:    0x000000000000109a    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 25 (in hex `0x19`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x19`. `rcx` was `0x7ff65ad93014` and is now `0x5ffda0`. `rdx` was `0x4` and is now `0x10000`. `r8` was `0x109a` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa6c`. `r11` was `0x246` and is now `0x5ffca0`. `rip` was `0x7ff65ad914f5` and is now `0x7ff65ad914fa`. The instruction is 5 bytes long (`e8 66 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 44, line 92: `jmp .main_Pop_Registers`

*done*

```text
(gdb) x/i $rip
=> 0x7ff65ad914fa <main.main_Read+87>:    jmp    0x7ff65ad91508 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad91508     <main.main_Pop_Regi…
  rbx 0xfd180            1036672                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x0000000000000004
0x5ffe60:    0x000000000000109a    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** This jump asks nothing. It always goes to `.main_Pop_Registers`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff65ad914fa` and is now `0x7ff65ad91508`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 44, line 97: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff65ad91508 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad9150a     <main.main_Pop_Regi…
  rbx 0xfd180            1036672                r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000000fd180    0x0000000000000004
0x5ffe60:    0x000000000000109a    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 25 (in hex `0x19`).
- **Registers:**  `rax` was `0x19` and is now `0x0`. `rip` was `0x7ff65ad91508` and is now `0x7ff65ad9150a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 44, line 98: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff65ad9150a <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad9150e     <main.main_Pop_Regi…
  rbx 0xfd180            1036672                r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff65ad97040
0x5ffe88:    0x00007ff65ad910c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff65ad91520    0x00000000005ffedc
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff65ad9150a` and is now `0x7ff65ad9150e`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 39 of 44, line 99: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff65ad9150e <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad91510     <main.main_Pop_Regi…
  rbx 0xfd180            1036672                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff65ad91520
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x4` and is now `0x1`. `rip` was `0x7ff65ad9150e` and is now `0x7ff65ad91510`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 40 of 44, line 100: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff65ad91510 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad91511     <main.main_Pop_Regi…
* rbx 0x7ff65ad97040     140696062881856        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff65ad910c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff65ad91520    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff65ad97040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xfd180` and is now `0x7ff65ad97040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff65ad91510` and is now `0x7ff65ad91511`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 d9 5a f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 41 of 44, line 101: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff65ad91511 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad910c9     <__tmainCRTStartup+…
  rbx 0x7ff65ad97040     140696062881856        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xfbdc0            1031616                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0xf8810            1017872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff65ad91520
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff65ad910c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff65ad91511` and is now `0x7ff65ad910c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 d9 5a f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+30
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 42 of 44, line 63: `je .main_No_File`

*no, say it*

```text
(gdb) x/i $rip
=> 0x7ff65ad9146e <main+30>:    je     0x7ff65ad914fc <main.main_No_File>
(gdb) stepi
(gdb) info registers
  rax 0x7cd180           8180096                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad914fc     <main.main_No_File>
  rbx 0x7ff65ad97040     140696062881856        r9  0x7c88e0           8161504                eflags 0x242              [ ZF IF ]
  rcx 0x1                1                      r10 0x7c0000           8126464                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7cbdc0           8175040                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8810           8161296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007cd180    0x00007ff65ad97040
0x5ffe60:    0x0000000000000001    0x00000000007cd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_No_File`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff65ad9146e` and is now `0x7ff65ad914fc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 44, line 94: `lea rcx, [Text_No]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff65ad914fc <main.main_No_File>:    lea    rcx,[rip+0x1b2a]        # 0x7ff65ad9302d <Text_No>
(gdb) stepi
(gdb) info registers
  rax 0x7cd180           8180096                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad91503     <main.main_No_File+…
  rbx 0x7ff65ad97040     140696062881856        r9  0x7c88e0           8161504                eflags 0x242              [ ZF IF ]
* rcx 0x7ff65ad9302d     140696062865453        r10 0x7c0000           8126464                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7cbdc0           8175040                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8810           8161296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007cd180    0x00007ff65ad97040
0x5ffe60:    0x0000000000000001    0x00000000007cd180
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65ad9302d` goes into `rcx`. This is the address of `Text_No`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff65ad9302d`. `rip` was `0x7ff65ad914fc` and is now `0x7ff65ad91503`. The instruction is 7 bytes long (`48 8d 0d 2a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 44, line 95: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff65ad91503 <main.main_No_File+7>:    call   0x7ff65ad92660 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x17               23                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65ad91508     <main.main_Pop_Regi…
  rbx 0x7ff65ad97040     140696062881856      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7cbdc0           8175040                es     0x2b               43
  rbp 0x7ff65ad97048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8810           8161296                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007cd180    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x00000000007c88e0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff65ad97040    0x00007ff65ad910c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 23 (in hex `0x17`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7cd180` and is now `0x17`. `rcx` was `0x7ff65ad9302d` and is now `0x5ffda0`. `r9` was `0x7c88e0` and is now `0x2042`. `r10` was `0x7c0000` and is now `0x1`. `r11` was `0x5ffd20` and is now `0x5ffca0`. `rip` was `0x7ff65ad91503` and is now `0x7ff65ad91508`. The instruction is 5 bytes long (`e8 58 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

---

## `direct.asm`: the source code

```nasm
;
; FILE: direct.asm
;
; DESCRIPTION:
; Writes a file without the C library.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern CloseHandle                                              ; closes a file
extern CreateFileA                                              ; opens a file
extern printf                                                   ; writes text on the screen
extern WriteFile                                                ; writes bytes into a file

global main                                                     ; let the linker see main

WRITING                       equ 0x40000000                    ; we want to write
CREATE_ALWAYS                 equ 2                             ; make the file, begin empty
NORMAL                        equ 0x80                          ; a normal file

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "direct.txt", 0                                     ; name of the file
Line:
  db        "written by hand", 10                               ; bytes for the file
Line_End:
Text:
  db        "%d bytes written", 10, 0                           ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system to open, write and close.
;
; @details These are the calls behind fopen, fwrite and fclose.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 72                                             ; 32 bytes, places 5 to 7, a number
.main_Open:
  lea       rcx, [Name_File]                                    ; place 1: address of the name
  mov       edx, WRITING                                        ; place 2: we want to write
  xor       r8d, r8d                                            ; place 3: nobody else may use it
  xor       r9d, r9d                                            ; place 4: nothing special
  mov       qword [rsp+32], CREATE_ALWAYS                       ; place 5: begin empty
  mov       qword [rsp+40], NORMAL                              ; place 6: a normal file
  mov       qword [rsp+48], 0                                   ; place 7: nothing special
  call      CreateFileA                                         ; open it
  mov       rbx, rax                                            ; keep the number of the file
.main_Write:
  mov       rcx, rbx                                            ; place 1: the file
  lea       rdx, [Line]                                         ; place 2: address of the bytes
  mov       r8d, Line_End-Line                                  ; place 3: how many
  lea       r9, [rsp+56]                                        ; place 4: how many were written
  mov       qword [rsp+32], 0                                   ; place 5: nothing special
  call      WriteFile                                           ; write them
  mov       r12d, [rsp+56]                                      ; keep the count
.main_Close:
  mov       rcx, rbx                                            ; load the file
  call      CloseHandle                                         ; close it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r12d                                           ; load the count
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 72                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                            | **What it does**                                             |
| -------- | ----------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                       | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern CloseHandle`                | `CloseHandle` is not in this file. The linker finds it in a library. |
| 15       | `extern CreateFileA`                | `CreateFileA` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                     | `printf` is not in this file. The linker finds it in a library. |
| 17       | `extern WriteFile`                  | `WriteFile` is not in this file. The linker finds it in a library. |
| 19       | `global main`                       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `WRITING equ 0x40000000`            | It gives a number a name: `WRITING` means `0x40000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `CREATE_ALWAYS equ 2`               | It gives a number a name: `CREATE_ALWAYS` means `2` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 23       | `NORMAL equ 0x80`                   | It gives a number a name: `NORMAL` means `0x80` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `section .data`                     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 30       | `Name_File:`                        | A name for the memory that follows. In the code, `Name_File` is the address of its first byte, and `[Name_File]` is what lies there. |
| 31       | `db "direct.txt", 0`                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 32       | `Line:`                             | A name for the memory that follows. In the code, `Line` is the address of its first byte, and `[Line]` is what lies there. |
| 33       | `db "written by hand", 10`          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. |
| 34       | `Line_End:`                         | A name for the memory that follows. In the code, `Line_End` is the address of its first byte, and `[Line_End]` is what lies there. |
| 35       | `Text:`                             | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 36       | `db "%d bytes written", 10, 0`      | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 42       | `section .text`                     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 52       | `main:`                             | The function `main` begins here. What it does: Asks the system to open, write and close. |
| 53       | `.main_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 54       | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 55       | `push r12`                          | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 56       | `sub rsp, 72`                       | It makes `rsp` 72 smaller. That takes 72 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 57       | `.main_Open:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Open`. |
| 58       | `lea rcx, [Name_File]`              | It works out the address of `Name_File` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 59       | `mov edx, WRITING`                  | It puts the number `WRITING` (that is 0x40000000) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 60       | `xor r8d, r8d`                      | It compares `r8d` with itself, bit by bit. Equal bits give 0, so `r8d` becomes 0. This is the short way to write 0 into a register. Writing to `r8d` sets the upper half of `r8` to 0. ZF becomes 1. |
| 61       | `xor r9d, r9d`                      | It compares `r9d` with itself, bit by bit. Equal bits give 0, so `r9d` becomes 0. This is the short way to write 0 into a register. Writing to `r9d` sets the upper half of `r9` to 0. ZF becomes 1. |
| 62       | `mov qword [rsp+32], CREATE_ALWAYS` | It copies the number `CREATE_ALWAYS` (that is 2) into the memory at the address in `rsp` plus 32 (8 bytes). The old number there is gone. No flag changes. |
| 63       | `mov qword [rsp+40], NORMAL`        | It copies the number `NORMAL` (that is 0x80) into the memory at the address in `rsp` plus 40 (8 bytes). The old number there is gone. No flag changes. |
| 64       | `mov qword [rsp+48], 0`             | It copies the number 0 into the memory at the address in `rsp` plus 48 (8 bytes). The old number there is gone. No flag changes. |
| 65       | `call CreateFileA`                  | It calls the function `CreateFileA`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CreateFileA`. When `CreateFileA` is done, its `ret` comes back to the next line. What `CreateFileA` does: opens a file. |
| 66       | `mov rbx, rax`                      | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 67       | `.main_Write:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Write`. |
| 68       | `mov rcx, rbx`                      | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 69       | `lea rdx, [Line]`                   | It works out the address of `Line` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `mov r8d, Line_End-Line`            | It puts the number `Line_End-Line` into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 71       | `lea r9, [rsp+56]`                  | It works out the address in `rsp` plus 56 and puts this address into `r9`. It only calculates: it does not read the memory. No flag changes. |
| 72       | `mov qword [rsp+32], 0`             | It copies the number 0 into the memory at the address in `rsp` plus 32 (8 bytes). The old number there is gone. No flag changes. |
| 73       | `call WriteFile`                    | It calls the function `WriteFile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WriteFile`. When `WriteFile` is done, its `ret` comes back to the next line. What `WriteFile` does: writes bytes into a file. |
| 74       | `mov r12d, [rsp+56]`                | It goes to the memory at the address in `rsp` plus 56, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 75       | `.main_Close:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 76       | `mov rcx, rbx`                      | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 77       | `call CloseHandle`                  | It calls the function `CloseHandle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseHandle`. When `CloseHandle` is done, its `ret` comes back to the next line. What `CloseHandle` does: closes a file. |
| 78       | `lea rcx, [Text]`                   | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 79       | `mov edx, r12d`                     | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 80       | `call printf`                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 81       | `.main_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 82       | `xor eax, eax`                      | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 83       | `add rsp, 72`                       | It adds 72 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 84       | `pop r12`                           | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 85       | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 86       | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `direct` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK054
PS> nasm -f win64 direct.asm
PS> gcc direct.obj -o direct.exe
PS> gdb -q .\direct.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff79c2d1450 in main ()
(gdb) x/i $rip
=> 0x7ff79c2d1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 54 direct
```

#### Step 1 of 29, line 54: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff79c2d1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff79c2d7170     140701453873520        r8  0x7c71e0           8155616              * rip    0x7ff79c2d1451     <main+1>
  rbx 0x7ff79c2d7040     140701453873216        r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6840b5d17a4e     114627137600078        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff79c2d7040    0x00007ff79c2d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff79c2d14e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff79c2d7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff79c2d1450` and is now `0x7ff79c2d1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 2d 9c f7 7f 00 00`. As a number that is `0x7ff79c2d7040`.

#### Step 2 of 29, line 55: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff79c2d1451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff79c2d7170     140701453873520        r8  0x7c71e0           8155616              * rip    0x7ff79c2d1453     <main+3>
  rbx 0x7ff79c2d7040     140701453873216        r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6840b5d17a4e     114627137600078        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff79c2d7040
0x5ffe88:    0x00007ff79c2d10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff79c2d14e0    0x00000000005ffedc
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff79c2d1451` and is now `0x7ff79c2d1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 29, line 56: `sub rsp, 72`

*32 bytes, places 5 to 7, a number*

```text
(gdb) x/i $rip
=> 0x7ff79c2d1453 <main+3>:    sub    rsp,0x48
(gdb) stepi
(gdb) info registers
  rax 0x7ff79c2d7170     140701453873520        r8  0x7c71e0           8155616              * rip    0x7ff79c2d1457     <main.main_Open>
  rbx 0x7ff79c2d7040     140701453873216        r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6840b5d17a4e     114627137600078        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff79c2d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 72 = 6290992 and puts the result into `rsp`. It makes room on the stack: 72 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe30`. `rip` was `0x7ff79c2d1453` and is now `0x7ff79c2d1457`. The instruction is 4 bytes long (`48 83 ec 48`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 29, line 58: `lea rcx, [Name_File]`

*place 1: address of the name*

```text
(gdb) x/i $rip
=> 0x7ff79c2d1457 <main.main_Open>:    lea    rcx,[rip+0x1ba2]        # 0x7ff79c2d3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff79c2d7170     140701453873520        r8  0x7c71e0           8155616              * rip    0x7ff79c2d145e     <main.main_Open+7>
  rbx 0x7ff79c2d7040     140701453873216        r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
* rcx 0x7ff79c2d3000     140701453856768        r10 0x6840b5d17a4e     114627137600078        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff79c2d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff79c2d3000` goes into `rcx`. This is the address of `Name_File`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff79c2d3000`. `rip` was `0x7ff79c2d1457` and is now `0x7ff79c2d145e`. The instruction is 7 bytes long (`48 8d 0d a2 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 29, line 59: `mov edx, WRITING`

*place 2: we want to write*

```text
(gdb) x/i $rip
=> 0x7ff79c2d145e <main.main_Open+7>:    mov    edx,0x40000000
(gdb) stepi
(gdb) info registers
  rax 0x7ff79c2d7170     140701453873520        r8  0x7c71e0           8155616              * rip    0x7ff79c2d1463     <main.main_Open+12>
  rbx 0x7ff79c2d7040     140701453873216        r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
  rcx 0x7ff79c2d3000     140701453856768        r10 0x6840b5d17a4e     114627137600078        cs     0x33               51
* rdx 0x40000000         1073741824             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff79c2d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It puts the number `0x40000000` into `edx`. That fills 4 bytes. Before, `edx` held `0x7bdef0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7bdef0` and is now `0x40000000`. `rip` was `0x7ff79c2d145e` and is now `0x7ff79c2d1463`. The instruction is 5 bytes long (`ba 00 00 00 40`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 29, line 60: `xor r8d, r8d`

*place 3: nobody else may use it*

```text
(gdb) x/i $rip
=> 0x7ff79c2d1463 <main.main_Open+12>:    xor    r8d,r8d
(gdb) stepi
(gdb) info registers
  rax 0x7ff79c2d7170     140701453873520      * r8  0x0                0                    * rip    0x7ff79c2d1466     <main.main_Open+15>
  rbx 0x7ff79c2d7040     140701453873216        r9  0x7c36f8           8140536              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff79c2d3000     140701453856768        r10 0x6840b5d17a4e     114627137600078        cs     0x33               51
  rdx 0x40000000         1073741824             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff79c2d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r8d`. Before, it held 8155616 (in hex `0x7c71e0`).
- **Registers:**  `r8` was `0x7c71e0` and is now `0x0`. `rip` was `0x7ff79c2d1463` and is now `0x7ff79c2d1466`. The instruction is 3 bytes long (`45 31 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 29, line 61: `xor r9d, r9d`

*place 4: nothing special*

```text
(gdb) x/i $rip
=> 0x7ff79c2d1466 <main.main_Open+15>:    xor    r9d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x7ff79c2d7170     140701453873520        r8  0x0                0                    * rip    0x7ff79c2d1469     <main.main_Open+18>
  rbx 0x7ff79c2d7040     140701453873216      * r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff79c2d3000     140701453856768        r10 0x6840b5d17a4e     114627137600078        cs     0x33               51
  rdx 0x40000000         1073741824             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff79c2d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r9d`. Before, it held 8140536 (in hex `0x7c36f8`).
- **Registers:**  `r9` was `0x7c36f8` and is now `0x0`. `rip` was `0x7ff79c2d1466` and is now `0x7ff79c2d1469`. The instruction is 3 bytes long (`45 31 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 29, line 62: `mov qword [rsp+32], CREATE_ALWAYS`

*place 5: begin empty*

```text
(gdb) x/i $rip
=> 0x7ff79c2d1469 <main.main_Open+18>:    mov    QWORD PTR [rsp+0x20],0x2
(gdb) x/8xb 0x5ffe50
0x5ffe50:    0x40    0x70    0x2d    0x9c    0xf7    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff79c2d7170     140701453873520        r8  0x0                0                    * rip    0x7ff79c2d1472     <main.main_Open+27>
  rbx 0x7ff79c2d7040     140701453873216        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff79c2d3000     140701453856768        r10 0x6840b5d17a4e     114627137600078        cs     0x33               51
  rdx 0x40000000         1073741824             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x0000000000000002    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x5ffe50
0x5ffe50:    0x02    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290992 (in hex `0x5ffe30`). It calculates `rsp+0x20` and gets `0x5ffe50`. It puts the number `2` into the memory at `[rsp+32]`. That fills 8 bytes. Before, the memory at `[rsp+32]` held `0x7ff79c2d7040`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff79c2d1469` and is now `0x7ff79c2d1472`. The instruction is 9 bytes long (`48 c7 44 24 20 02 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe50` were `40 70 2d 9c f7 7f 00 00` and are now `02 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `2`.

#### Step 9 of 29, line 63: `mov qword [rsp+40], NORMAL`

*place 6: a normal file*

```text
(gdb) x/i $rip
=> 0x7ff79c2d1472 <main.main_Open+27>:    mov    QWORD PTR [rsp+0x28],0x80
(gdb) x/8xb 0x5ffe58
0x5ffe58:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff79c2d7170     140701453873520        r8  0x0                0                    * rip    0x7ff79c2d147b     <main.main_Open+36>
  rbx 0x7ff79c2d7040     140701453873216        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff79c2d3000     140701453856768        r10 0x6840b5d17a4e     114627137600078        cs     0x33               51
  rdx 0x40000000         1073741824             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x0000000000000002    0x0000000000000080
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x5ffe58
0x5ffe58:    0x80    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290992 (in hex `0x5ffe30`). It calculates `rsp+0x28` and gets `0x5ffe58`. It puts the number 128 (in hex `0x80`) into the memory at `[rsp+40]`. That fills 8 bytes. Before, the memory at `[rsp+40]` held `1`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff79c2d1472` and is now `0x7ff79c2d147b`. The instruction is 9 bytes long (`48 c7 44 24 28 80 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe58` were `01 00 00 00 00 00 00 00` and are now `80 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 128 (in hex `0x80`).

#### Step 10 of 29, line 64: `mov qword [rsp+48], 0`

*place 7: nothing special*

```text
(gdb) x/i $rip
=> 0x7ff79c2d147b <main.main_Open+36>:    mov    QWORD PTR [rsp+0x30],0x0
(gdb) x/8xb 0x5ffe60
0x5ffe60:    0x20    0x9e    0xfe    0x15    0xfd    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff79c2d7170     140701453873520        r8  0x0                0                    * rip    0x7ff79c2d1484     <main.main_Open+45>
  rbx 0x7ff79c2d7040     140701453873216        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff79c2d3000     140701453856768        r10 0x6840b5d17a4e     114627137600078        cs     0x33               51
  rdx 0x40000000         1073741824             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x0000000000000002    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x00000000005ffe90
(gdb) x/8xb 0x5ffe60
0x5ffe60:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290992 (in hex `0x5ffe30`). It calculates `rsp+0x30` and gets `0x5ffe60`. It puts the number `0` into the memory at `[rsp+48]`. That fills 8 bytes. Before, the memory at `[rsp+48]` held `0x7ffd15fe9e20`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff79c2d147b` and is now `0x7ff79c2d1484`. The instruction is 9 bytes long (`48 c7 44 24 30 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `20 9e fe 15 fd 7f 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 11 of 29, line 65: `call CreateFileA`

*open it*

```text
(gdb) x/i $rip
=> 0x7ff79c2d1484 <main.main_Open+45>:    call   0x7ff79c2d28d8 <CreateFileA>
(gdb) nexti
(gdb) info registers
* rax 0xb0               176                  * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79c2d1489     <main.main_Open+50>
  rbx 0x7ff79c2d7040     140701453873216      * r9  0x7bdf30           8118064              * eflags 0x206              [ PF IF ]
* rcx 0x7b0000           8060928              * r10 0x7b0000           8060928                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffe10           6290960                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff79c2d7040    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x00000000005ffe90
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CreateFileA`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 176 (in hex `0xb0`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff79c2d7170` and is now `0xb0`. `rcx` was `0x7ff79c2d3000` and is now `0x7b0000`. `rdx` was `0x40000000` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x7bdf30`. `r10` was `0x6840b5d17a4e` and is now `0x7b0000`. `r11` was `0x5ffe88` and is now `0x5ffe10`. `rip` was `0x7ff79c2d1484` and is now `0x7ff79c2d1489`. The instruction is 5 bytes long (`e8 4f 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 29, line 66: `mov rbx, rax`

*keep the number of the file*

```text
(gdb) x/i $rip
=> 0x7ff79c2d1489 <main.main_Open+50>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79c2d148c     <main.main_Write>
* rbx 0xb0               176                    r9  0x7bdf30           8118064                eflags 0x206              [ PF IF ]
  rcx 0x7b0000           8060928                r10 0x7b0000           8060928                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffe10           6290960                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff79c2d7040    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x00000000005ffe90
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 176 (in hex `0xb0`). Before, `rbx` held `0x7ff79c2d7040`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff79c2d7040` and is now `0xb0`. `rip` was `0x7ff79c2d1489` and is now `0x7ff79c2d148c`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 29, line 68: `mov rcx, rbx`

*place 1: the file*

```text
(gdb) x/i $rip
=> 0x7ff79c2d148c <main.main_Write>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79c2d148f     <main.main_Write+3>
  rbx 0xb0               176                    r9  0x7bdf30           8118064                eflags 0x206              [ PF IF ]
* rcx 0xb0               176                    r10 0x7b0000           8060928                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffe10           6290960                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff79c2d7040    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x00000000005ffe90
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 176 (in hex `0xb0`). Before, `rcx` held `0x7b0000`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7b0000` and is now `0xb0`. `rip` was `0x7ff79c2d148c` and is now `0x7ff79c2d148f`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 29, line 69: `lea rdx, [Line]`

*place 2: address of the bytes*

```text
(gdb) x/i $rip
=> 0x7ff79c2d148f <main.main_Write+3>:    lea    rdx,[rip+0x1b75]        # 0x7ff79c2d300b <Line>
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79c2d1496     <main.main_Write+10>
  rbx 0xb0               176                    r9  0x7bdf30           8118064                eflags 0x206              [ PF IF ]
  rcx 0xb0               176                    r10 0x7b0000           8060928                cs     0x33               51
* rdx 0x7ff79c2d300b     140701453856779        r11 0x5ffe10           6290960                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff79c2d7040    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x00000000005ffe90
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff79c2d300b` goes into `rdx`. This is the address of `Line`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff79c2d300b`. `rip` was `0x7ff79c2d148f` and is now `0x7ff79c2d1496`. The instruction is 7 bytes long (`48 8d 15 75 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 29, line 70: `mov r8d, Line_End-Line`

*place 3: how many*

```text
(gdb) x/i $rip
=> 0x7ff79c2d1496 <main.main_Write+10>:    mov    r8d,0x10
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                  * r8  0x10               16                   * rip    0x7ff79c2d149c     <main.main_Write+16>
  rbx 0xb0               176                    r9  0x7bdf30           8118064                eflags 0x206              [ PF IF ]
  rcx 0xb0               176                    r10 0x7b0000           8060928                cs     0x33               51
  rdx 0x7ff79c2d300b     140701453856779        r11 0x5ffe10           6290960                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff79c2d7040    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x00000000005ffe90
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x10`. `rip` was `0x7ff79c2d1496` and is now `0x7ff79c2d149c`. The instruction is 6 bytes long (`41 b8 10 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 29, line 71: `lea r9, [rsp+56]`

*place 4: how many were written*

```text
(gdb) x/i $rip
=> 0x7ff79c2d149c <main.main_Write+16>:    lea    r9,[rsp+0x38]
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x10               16                   * rip    0x7ff79c2d14a1     <main.main_Write+21>
  rbx 0xb0               176                  * r9  0x5ffe68           6291048                eflags 0x206              [ PF IF ]
  rcx 0xb0               176                    r10 0x7b0000           8060928                cs     0x33               51
  rdx 0x7ff79c2d300b     140701453856779        r11 0x5ffe10           6290960                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff79c2d7040    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x00000000005ffe90
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rsp` holds 6290992 (in hex `0x5ffe30`). The result 6291048 (in hex `0x5ffe68`) goes into `r9`.
- **Registers:**  `r9` was `0x7bdf30` and is now `0x5ffe68`. `rip` was `0x7ff79c2d149c` and is now `0x7ff79c2d14a1`. The instruction is 5 bytes long (`4c 8d 4c 24 38`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 29, line 72: `mov qword [rsp+32], 0`

*place 5: nothing special*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14a1 <main.main_Write+21>:    mov    QWORD PTR [rsp+0x20],0x0
(gdb) x/8xb 0x5ffe50
0x5ffe50:    0x02    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x10               16                   * rip    0x7ff79c2d14aa     <main.main_Write+30>
  rbx 0xb0               176                    r9  0x5ffe68           6291048                eflags 0x206              [ PF IF ]
  rcx 0xb0               176                    r10 0x7b0000           8060928                cs     0x33               51
  rdx 0x7ff79c2d300b     140701453856779        r11 0x5ffe10           6290960                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff79c2d7040    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x00000000005ffe90
(gdb) x/8xb 0x5ffe50
0x5ffe50:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290992 (in hex `0x5ffe30`). It calculates `rsp+0x20` and gets `0x5ffe50`. It puts the number `0` into the memory at `[rsp+32]`. That fills 8 bytes. Before, the memory at `[rsp+32]` held `2`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff79c2d14a1` and is now `0x7ff79c2d14aa`. The instruction is 9 bytes long (`48 c7 44 24 20 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe50` were `02 00 00 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 18 of 29, line 73: `call WriteFile`

*write them*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14aa <main.main_Write+30>:    call   0x7ff79c2d2880 <WriteFile>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffdb8           6290872              * rip    0x7ff79c2d14af     <main.main_Write+35>
  rbx 0xb0               176                  * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x0                0                    * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000000000b0    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x00000000005ffe68
0x5ffe50:    0x0000000000000000    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x0000000000000010
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It calls a function that we did not write: `WriteFile`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xb0` and is now `0x1`. `rcx` was `0xb0` and is now `0x0`. `rdx` was `0x7ff79c2d300b` and is now `0x0`. `r8` was `0x10` and is now `0x5ffdb8`. `r9` was `0x5ffe68` and is now `0x0`. `r10` was `0x7b0000` and is now `0x0`. `r11` was `0x5ffe10` and is now `0x246`. `rip` was `0x7ff79c2d14aa` and is now `0x7ff79c2d14af`. The instruction is 5 bytes long (`e8 d1 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 29, line 74: `mov r12d, [rsp+56]`

*keep the count*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14af <main.main_Write+35>:    mov    r12d,DWORD PTR [rsp+0x38]
(gdb) x/4xb 0x5ffe68
0x5ffe68:    0x10    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffdb8           6290872              * rip    0x7ff79c2d14b4     <main.main_Close>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x10               16                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000000000b0    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x00000000005ffe68
0x5ffe50:    0x0000000000000000    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x0000000000000010
(gdb) x/4xb 0x5ffe68
0x5ffe68:    0x10    0x00    0x00    0x00
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290992 (in hex `0x5ffe30`). It calculates `rsp+0x38` and gets `0x5ffe68`. It copies 4 bytes from the memory at `[rsp+56]` into `r12d`. The number is 16 (in hex `0x10`). Before, `r12d` held `1`. That old number is gone now. The memory at `[rsp+56]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x10`. `rip` was `0x7ff79c2d14af` and is now `0x7ff79c2d14b4`. The instruction is 5 bytes long (`44 8b 64 24 38`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe68`: `10 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 16 (in hex `0x10`).

#### Step 20 of 29, line 76: `mov rcx, rbx`

*load the file*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14b4 <main.main_Close>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffdb8           6290872              * rip    0x7ff79c2d14b7     <main.main_Close+3>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000000000b0    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x00000000005ffe68
0x5ffe50:    0x0000000000000000    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x0000000000000010
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 176 (in hex `0xb0`). Before, `rcx` held `0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x0` and is now `0xb0`. `rip` was `0x7ff79c2d14b4` and is now `0x7ff79c2d14b7`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 29, line 77: `call CloseHandle`

*close it*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14b7 <main.main_Close+3>:    call   0x7ff79c2d28e0 <CloseHandle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x5ffdf8           6290936              * rip    0x7ff79c2d14bc     <main.main_Close+8>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000000000b0    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x00000000005ffe68
0x5ffe50:    0x0000000000000000    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x0000000000000010
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CloseHandle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xb0` and is now `0x7ffd189765d4`. `r8` was `0x5ffdb8` and is now `0x5ffdf8`. `rip` was `0x7ff79c2d14b7` and is now `0x7ff79c2d14bc`. The instruction is 5 bytes long (`e8 24 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 29, line 78: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14bc <main.main_Close+8>:    lea    rcx,[rip+0x1b58]        # 0x7ff79c2d301b <Text>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffdf8           6290936              * rip    0x7ff79c2d14c3     <main.main_Close+15>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff79c2d301b     140701453856795        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000000000b0    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x00000000005ffe68
0x5ffe50:    0x0000000000000000    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x0000000000000010
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff79c2d301b` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ffd189765d4` and is now `0x7ff79c2d301b`. `rip` was `0x7ff79c2d14bc` and is now `0x7ff79c2d14c3`. The instruction is 7 bytes long (`48 8d 0d 58 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 29, line 79: `mov edx, r12d`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14c3 <main.main_Close+15>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffdf8           6290936              * rip    0x7ff79c2d14c6     <main.main_Close+18>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff79c2d301b     140701453856795        r10 0x0                0                      cs     0x33               51
* rdx 0x10               16                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000000000b0    0x0000000000000001
0x5ffe40:    0x000000000000003f    0x00000000005ffe68
0x5ffe50:    0x0000000000000000    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x0000000000000010
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is 16 (in hex `0x10`). Before, `edx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x10`. `rip` was `0x7ff79c2d14c3` and is now `0x7ff79c2d14c6`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 29, line 80: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14c6 <main.main_Close+18>:    call   0x7ff79c2d2620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x11               17                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79c2d14cb     <main.main_Pop_Regi…
  rbx 0xb0               176                  * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000000000b0    0x0000000000000010
0x5ffe40:    0x00000000005ffdf8    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x0000000000000010
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 17 (in hex `0x11`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x11`. `rcx` was `0x7ff79c2d301b` and is now `0x5ffd80`. `rdx` was `0x10` and is now `0x10000`. `r8` was `0x5ffdf8` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x1`. `r11` was `0x246` and is now `0x5ffc80`. `rip` was `0x7ff79c2d14c6` and is now `0x7ff79c2d14cb`. The instruction is 5 bytes long (`e8 55 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 29, line 82: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14cb <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79c2d14cd     <main.main_Pop_Regi…
  rbx 0xb0               176                    r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd80           6290816                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000000000b0    0x0000000000000010
0x5ffe40:    0x00000000005ffdf8    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000080
0x5ffe60:    0x0000000000000000    0x0000000000000010
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 17 (in hex `0x11`).
- **Registers:**  `rax` was `0x11` and is now `0x0`. `rip` was `0x7ff79c2d14cb` and is now `0x7ff79c2d14cd`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 29, line 83: `add rsp, 72`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14cd <main.main_Pop_Registers+2>:    add    rsp,0x48
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79c2d14d1     <main.main_Pop_Regi…
  rbx 0xb0               176                    r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff79c2d7040
0x5ffe88:    0x00007ff79c2d10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff79c2d14e0    0x00000000005ffedc
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 72 = 6291064 and puts the result into `rsp`. It gives 72 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe78`. `rip` was `0x7ff79c2d14cd` and is now `0x7ff79c2d14d1`. The instruction is 4 bytes long (`48 83 c4 48`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 27 of 29, line 84: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14d1 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79c2d14d3     <main.main_Pop_Regi…
  rbx 0xb0               176                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff79c2d7040    0x00007ff79c2d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff79c2d14e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x10` and is now `0x1`. `rip` was `0x7ff79c2d14d1` and is now `0x7ff79c2d14d3`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 28 of 29, line 85: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14d3 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79c2d14d4     <main.main_Pop_Regi…
* rbx 0x7ff79c2d7040     140701453873216        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff79c2d10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff79c2d14e0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff79c2d7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xb0` and is now `0x7ff79c2d7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff79c2d14d3` and is now `0x7ff79c2d14d4`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 2d 9c f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 29 of 29, line 86: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff79c2d14d4 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79c2d10c9     <__tmainCRTStartup+…
  rbx 0x7ff79c2d7040     140701453873216        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff79c2d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff79c2d14e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/45xb 0x7ff79c2d3000
0x7ff79c2d3000 <__data_start__>:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x7ff79c2d3008 <__data_start__+8>:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x7ff79c2d3010 <Line+5>:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x7ff79c2d3018 <Line+13>:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x7ff79c2d3020 <Text+5>:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x7ff79c2d3028 <Text+13>:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff79c2d10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff79c2d14d4` and is now `0x7ff79c2d10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 2d 9c f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `hexdump.asm`: the source code

```nasm
;
; FILE: hexdump.asm
;
; DESCRIPTION:
; Looks into a file byte by byte.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fwrite                                                   ; writes bytes into a file
extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

ROW                           equ 8                             ; bytes in one row

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "tiny.wad", 0                                       ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Tiny:
  db        "PWAD"                                              ; kind of file
  dd        1                                                   ; how many parts it has
  dd        16                                                  ; where the list of parts begins
  dd        42                                                  ; the only part: one number
  dd        12, 4                                               ; part 0: its place and its size
  db        "HELLO", 0, 0, 0                                    ; part 0: its name, 8 bytes
Form_Place:
  db        "%04X  ", 0                                         ; place in the file
Form_Byte:
  db        "%02X ", 0                                          ; one byte
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Row:
  resb      ROW                                                 ; one row of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows eight bytes as hex and as letters.
;
; @details A byte that is no letter becomes a point.
;
; @param   rcx  address of the bytes
; @param   edx  place in the file
; @retval  None
;
Show_Row:
.Show_Row_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  lea       rcx, [Form_Place]                                   ; load address of the line
  call      printf                                              ; show the place
  xor       r12d, r12d                                          ; begin with byte 0
.Show_Row_Hex:
  lea       rcx, [Form_Byte]                                    ; load address of the line
  movzx     edx, byte [rbx+r12]                                 ; load one byte
  call      printf                                              ; show it
  inc       r12d                                                ; go to the next one
  cmp       r12d, ROW                                           ; compare with the count
  jl        .Show_Row_Hex                                       ; repeat for all
  mov       ecx, ' '                                            ; load the letter
  call      putchar                                             ; leave a place free
  xor       r12d, r12d                                          ; begin with byte 0 again
.Show_Row_Letter:
  movzx     eax, byte [rbx+r12]                                 ; load one byte
  mov       ecx, '.'                                            ; expect that it is no letter
  lea       r10d, [rax-32]                                      ; the letters begin with 32
  cmp       r10d, 95                                            ; and end before 127
  cmovb     ecx, eax                                            ; take it if it is one
  call      putchar                                             ; show it
  inc       r12d                                                ; go to the next one
  cmp       r12d, ROW                                           ; compare with the count
  jl        .Show_Row_Letter                                    ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Row_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Writes a tiny file and shows all its bytes.
;
; @details It reads eight bytes at a time until nothing is left.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Write]                                   ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Tiny]                                         ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, 32                                             ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write 32 bytes
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  xor       r12d, r12d                                          ; begin at place 0
.main_Next:
  lea       rcx, [Row]                                          ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, ROW                                            ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read one row
  cmp       eax, ROW                                            ; was it a whole row?
  jne       .main_Close                                         ; no, that is the end
  lea       rcx, [Row]                                          ; load address of the row
  mov       edx, r12d                                           ; load the place
  call      Show_Row                                            ; show it
  add       r12d, ROW                                           ; go to the next row
  jmp       .main_Next                                          ; repeat
.main_Close:
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  jmp       .main_Pop_Registers                                 ; done
.main_No_File:
  lea       rcx, [Text_No]                                      ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                             | **What it does**                                             |
| -------- | ------------------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`                        | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern fclose`                      | `fclose` is not in this file. The linker finds it in a library. |
| 15       | `extern fopen`                       | `fopen` is not in this file. The linker finds it in a library. |
| 16       | `extern fread`                       | `fread` is not in this file. The linker finds it in a library. |
| 17       | `extern fwrite`                      | `fwrite` is not in this file. The linker finds it in a library. |
| 18       | `extern printf`                      | `printf` is not in this file. The linker finds it in a library. |
| 19       | `extern putchar`                     | `putchar` is not in this file. The linker finds it in a library. |
| 21       | `global main`                        | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 23       | `ROW equ 8`                          | It gives a number a name: `ROW` means `8` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `section .data`                      | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 30       | `Name_File:`                         | A name for the memory that follows. In the code, `Name_File` is the address of its first byte, and `[Name_File]` is what lies there. |
| 31       | `db "tiny.wad", 0`                   | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 32       | `Mode_Write:`                        | A name for the memory that follows. In the code, `Mode_Write` is the address of its first byte, and `[Mode_Write]` is what lies there. |
| 33       | `db "wb", 0`                         | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 34       | `Mode_Read:`                         | A name for the memory that follows. In the code, `Mode_Read` is the address of its first byte, and `[Mode_Read]` is what lies there. |
| 35       | `db "rb", 0`                         | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `Tiny:`                              | A name for the memory that follows. In the code, `Tiny` is the address of its first byte, and `[Tiny]` is what lies there. |
| 37       | `db "PWAD"`                          | It writes text into memory. `db` means 1 byte for each letter. |
| 38       | `dd 1`                               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `dd 16`                              | It writes a number into memory. `dd` means 4 bytes for each number. |
| 40       | `dd 42`                              | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `dd 12, 4`                           | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `db "HELLO", 0, 0, 0`                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 43       | `Form_Place:`                        | A name for the memory that follows. In the code, `Form_Place` is the address of its first byte, and `[Form_Place]` is what lies there. |
| 44       | `db "%04X ", 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 45       | `Form_Byte:`                         | A name for the memory that follows. In the code, `Form_Byte` is the address of its first byte, and `[Form_Byte]` is what lies there. |
| 46       | `db "%02X ", 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 47       | `Text_No:`                           | A name for the memory that follows. In the code, `Text_No` is the address of its first byte, and `[Text_No]` is what lies there. |
| 48       | `db "There is no such file.", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 54       | `section .bss`                       | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 55       | `Row:`                               | A name for the memory that follows. In the code, `Row` is the address of its first byte, and `[Row]` is what lies there. |
| 56       | `resb ROW`                           | It reserves room in memory: `ROW` times 1 byte. It is 0 when the program starts. |
| 62       | `section .text`                      | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 73       | `Show_Row:`                          | The function `Show_Row` begins here. What it does: Shows eight bytes as hex and as letters. |
| 74       | `.Show_Row_Push_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Row_Push_Registers`. |
| 75       | `push rbx`                           | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 76       | `push r12`                           | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 77       | `sub rsp, 40`                        | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 78       | `mov rbx, rcx`                       | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 79       | `lea rcx, [Form_Place]`              | It works out the address of `Form_Place` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `call printf`                        | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 81       | `xor r12d, r12d`                     | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 82       | `.Show_Row_Hex:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Row_Hex`. |
| 83       | `lea rcx, [Form_Byte]`               | It works out the address of `Form_Byte` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 84       | `movzx edx, byte [rbx+r12]`          | It copies the number in memory at the address in `rbx` plus `r12` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 85       | `call printf`                        | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 86       | `inc r12d`                           | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 87       | `cmp r12d, ROW`                      | It compares the number in `r12d` (4 bytes) with the number `ROW` (that is 8). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 88       | `jl .Show_Row_Hex`                   | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Show_Row_Hex`. If no, it simply goes on with the next line. |
| 89       | `mov ecx, ' '`                       | It puts the letter (code 32) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 90       | `call putchar`                       | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 91       | `xor r12d, r12d`                     | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 92       | `.Show_Row_Letter:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Row_Letter`. |
| 93       | `movzx eax, byte [rbx+r12]`          | It copies the number in memory at the address in `rbx` plus `r12` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 94       | `mov ecx, '.'`                       | It puts the letter . (code 46) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 95       | `lea r10d, [rax-32]`                 | It works out the address in `rax` minus 32 and puts this address into `r10d`. It only calculates: it does not read the memory. No flag changes. |
| 96       | `cmp r10d, 95`                       | It compares the number in `r10d` (4 bytes) with the number 95. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 97       | `cmovb ecx, eax`                     | It copies the number in `eax` into `ecx`, but only if the first number was below the second, without a sign (CF is 1). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 98       | `call putchar`                       | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 99       | `inc r12d`                           | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 100      | `cmp r12d, ROW`                      | It compares the number in `r12d` (4 bytes) with the number `ROW` (that is 8). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 101      | `jl .Show_Row_Letter`                | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Show_Row_Letter`. If no, it simply goes on with the next line. |
| 102      | `mov ecx, 10`                        | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 103      | `call putchar`                       | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 104      | `.Show_Row_Pop_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Row_Pop_Registers`. |
| 105      | `add rsp, 40`                        | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 106      | `pop r12`                            | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 107      | `pop rbx`                            | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 108      | `ret`                                | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 118      | `main:`                              | The function `main` begins here. What it does: Writes a tiny file and shows all its bytes. |
| 119      | `.main_Push_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 120      | `push rbx`                           | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 121      | `push r12`                           | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 122      | `sub rsp, 40`                        | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 123      | `lea rcx, [Name_File]`               | It works out the address of `Name_File` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 124      | `lea rdx, [Mode_Write]`              | It works out the address of `Mode_Write` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 125      | `call fopen`                         | It calls the function `fopen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fopen`. When `fopen` is done, its `ret` comes back to the next line. What `fopen` does: opens a file. |
| 126      | `cmp rax, 0`                         | It compares the number in `rax` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 127      | `je .main_No_File`                   | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_No_File`. If no, it simply goes on with the next line. |
| 128      | `mov rbx, rax`                       | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 129      | `lea rcx, [Tiny]`                    | It works out the address of `Tiny` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 130      | `mov edx, 1`                         | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 131      | `mov r8d, 32`                        | It puts the number 32 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 132      | `mov r9, rbx`                        | It copies the number in `rbx` into `r9`. `rbx` keeps its number, the old number in `r9` is gone. No flag changes. |
| 133      | `call fwrite`                        | It calls the function `fwrite`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fwrite`. When `fwrite` is done, its `ret` comes back to the next line. What `fwrite` does: writes bytes into a file. |
| 134      | `mov rcx, rbx`                       | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 135      | `call fclose`                        | It calls the function `fclose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fclose`. When `fclose` is done, its `ret` comes back to the next line. What `fclose` does: closes a file. |
| 136      | `lea rcx, [Name_File]`               | It works out the address of `Name_File` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 137      | `lea rdx, [Mode_Read]`               | It works out the address of `Mode_Read` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 138      | `call fopen`                         | It calls the function `fopen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fopen`. When `fopen` is done, its `ret` comes back to the next line. What `fopen` does: opens a file. |
| 139      | `cmp rax, 0`                         | It compares the number in `rax` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 140      | `je .main_No_File`                   | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_No_File`. If no, it simply goes on with the next line. |
| 141      | `mov rbx, rax`                       | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 142      | `xor r12d, r12d`                     | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 143      | `.main_Next:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 144      | `lea rcx, [Row]`                     | It works out the address of `Row` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 145      | `mov edx, 1`                         | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 146      | `mov r8d, ROW`                       | It puts the number `ROW` (that is 8) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 147      | `mov r9, rbx`                        | It copies the number in `rbx` into `r9`. `rbx` keeps its number, the old number in `r9` is gone. No flag changes. |
| 148      | `call fread`                         | It calls the function `fread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fread`. When `fread` is done, its `ret` comes back to the next line. What `fread` does: reads bytes from a file. |
| 149      | `cmp eax, ROW`                       | It compares the number in `eax` (4 bytes) with the number `ROW` (that is 8). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 150      | `jne .main_Close`                    | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 151      | `lea rcx, [Row]`                     | It works out the address of `Row` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 152      | `mov edx, r12d`                      | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 153      | `call Show_Row`                      | It calls the function `Show_Row`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Row`. When `Show_Row` is done, its `ret` comes back to the next line. What `Show_Row` does: Shows eight bytes as hex and as letters. |
| 154      | `add r12d, ROW`                      | It adds the number `ROW` (that is 8) to `r12d` (4 bytes). The sum stays in `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 155      | `jmp .main_Next`                     | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 156      | `.main_Close:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 157      | `mov rcx, rbx`                       | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 158      | `call fclose`                        | It calls the function `fclose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fclose`. When `fclose` is done, its `ret` comes back to the next line. What `fclose` does: closes a file. |
| 159      | `jmp .main_Pop_Registers`            | It jumps to `.main_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 160      | `.main_No_File:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_No_File`. |
| 161      | `lea rcx, [Text_No]`                 | It works out the address of `Text_No` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 162      | `call printf`                        | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 163      | `.main_Pop_Registers:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 164      | `xor eax, eax`                       | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 165      | `add rsp, 40`                        | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 166      | `pop r12`                            | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 167      | `pop rbx`                            | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 168      | `ret`                                | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `hexdump` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK054
PS> nasm -f win64 hexdump.asm
PS> gcc hexdump.obj -o hexdump.exe
PS> gdb -q .\hexdump.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff78c9314c5 in main ()
(gdb) x/i $rip
=> 0x7ff78c9314c5 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 54 hexdump
```

#### Step 1 of 633, line 120: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff78c9314c5 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff78c937190     140701192122768        r8  0x7db100           8237312              * rip    0x7ff78c9314c6     <main+1>
  rbx 0x7ff78c937050     140701192122448        r9  0x7dd2c8           8245960                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xaf54b931d662     192778419164770        cs     0x33               51
  rdx 0x7dc090           8241296                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff78c931590
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff78c937050` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff78c9314c5` and is now `0x7ff78c9314c6`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `50 70 93 8c f7 7f 00 00`. As a number that is `0x7ff78c937050`.

#### Step 2 of 633, line 121: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff78c9314c6 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff78c937190     140701192122768        r8  0x7db100           8237312              * rip    0x7ff78c9314c8     <main+3>
  rbx 0x7ff78c937050     140701192122448        r9  0x7dd2c8           8245960                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xaf54b931d662     192778419164770        cs     0x33               51
  rdx 0x7dc090           8241296                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff78c937050
0x5ffe88:    0x00007ff78c9310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff78c931590    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff78c9314c6` and is now `0x7ff78c9314c8`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 633, line 122: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff78c9314c8 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff78c937190     140701192122768        r8  0x7db100           8237312              * rip    0x7ff78c9314cc     <main+7>
  rbx 0x7ff78c937050     140701192122448        r9  0x7dd2c8           8245960                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xaf54b931d662     192778419164770        cs     0x33               51
  rdx 0x7dc090           8241296                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff78c937050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff78c9314c8` and is now `0x7ff78c9314cc`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 633, line 123: `lea rcx, [Name_File]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff78c9314cc <main+7>:    lea    rcx,[rip+0x1b2d]        # 0x7ff78c933000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff78c937190     140701192122768        r8  0x7db100           8237312              * rip    0x7ff78c9314d3     <main+14>
  rbx 0x7ff78c937050     140701192122448        r9  0x7dd2c8           8245960                eflags 0x206              [ PF IF ]
* rcx 0x7ff78c933000     140701192105984        r10 0xaf54b931d662     192778419164770        cs     0x33               51
  rdx 0x7dc090           8241296                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff78c937050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c933000` goes into `rcx`. This is the address of `Name_File`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff78c933000`. `rip` was `0x7ff78c9314cc` and is now `0x7ff78c9314d3`. The instruction is 7 bytes long (`48 8d 0d 2d 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 633, line 124: `lea rdx, [Mode_Write]`

*load address of the way*

```text
(gdb) x/i $rip
=> 0x7ff78c9314d3 <main+14>:    lea    rdx,[rip+0x1b2f]        # 0x7ff78c933009 <Mode_Write>
(gdb) stepi
(gdb) info registers
  rax 0x7ff78c937190     140701192122768        r8  0x7db100           8237312              * rip    0x7ff78c9314da     <main+21>
  rbx 0x7ff78c937050     140701192122448        r9  0x7dd2c8           8245960                eflags 0x206              [ PF IF ]
  rcx 0x7ff78c933000     140701192105984        r10 0xaf54b931d662     192778419164770        cs     0x33               51
* rdx 0x7ff78c933009     140701192105993        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff78c937050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c933009` goes into `rdx`. This is the address of `Mode_Write`.
- **Registers:**  `rdx` was `0x7dc090` and is now `0x7ff78c933009`. `rip` was `0x7ff78c9314d3` and is now `0x7ff78c9314da`. The instruction is 7 bytes long (`48 8d 15 2f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 633, line 125: `call fopen`

*open the file*

```text
(gdb) x/i $rip
=> 0x7ff78c9314da <main+21>:    call   0x7ff78c932878 <fopen>
(gdb) nexti
(gdb) info registers
* rax 0x7d89b0           8227248              * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c9314df     <main+26>
  rbx 0x7ff78c937050     140701192122448      * r9  0x7dc0d0           8241360                eflags 0x206              [ PF IF ]
* rcx 0x1                1                    * r10 0x7d0000           8192000                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c937050
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It calls a function that we did not write: `fopen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 8227248 (in hex `0x7d89b0`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff78c937190` and is now `0x7d89b0`. `rcx` was `0x7ff78c933000` and is now `0x1`. `rdx` was `0x7ff78c933009` and is now `0x10000`. `r8` was `0x7db100` and is now `0x7ffffffffffffffc`. `r9` was `0x7dd2c8` and is now `0x7dc0d0`. `r10` was `0xaf54b931d662` and is now `0x7d0000`. `r11` was `0x5ffe88` and is now `0x5ffd20`. `rip` was `0x7ff78c9314da` and is now `0x7ff78c9314df`. The instruction is 5 bytes long (`e8 99 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 633, line 126: `cmp rax, 0`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff78c9314df <main+26>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c9314e3     <main+30>
  rbx 0x7ff78c937050     140701192122448        r9  0x7dc0d0           8241360              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c937050
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** `cmp` compares `rax`, which holds 8227248 (in hex `0x7d89b0`), with the number `0`. Secretly it subtracts: 8227248 − 0 = 8227248. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c9314df` and is now `0x7ff78c9314e3`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 633, line 127: `je .main_No_File`

*no, say it*

```text
(gdb) x/i $rip
=> 0x7ff78c9314e3 <main+30>:    je     0x7ff78c93156b <main.main_No_File>
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c9314e9     <main+36>
  rbx 0x7ff78c937050     140701192122448        r9  0x7dc0d0           8241360                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c937050
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff78c9314e3` and is now `0x7ff78c9314e9`. The instruction is 6 bytes long (`0f 84 82 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 633, line 128: `mov rbx, rax`

*keep the file*

```text
(gdb) x/i $rip
=> 0x7ff78c9314e9 <main+36>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c9314ec     <main+39>
* rbx 0x7d89b0           8227248                r9  0x7dc0d0           8241360                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c937050
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 8227248 (in hex `0x7d89b0`). Before, `rbx` held `0x7ff78c937050`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff78c937050` and is now `0x7d89b0`. `rip` was `0x7ff78c9314e9` and is now `0x7ff78c9314ec`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 633, line 129: `lea rcx, [Tiny]`

*place 1: address in memory*

```text
(gdb) x/i $rip
=> 0x7ff78c9314ec <main+39>:    lea    rcx,[rip+0x1b1c]        # 0x7ff78c93300f <Tiny>
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c9314f3     <main+46>
  rbx 0x7d89b0           8227248                r9  0x7dc0d0           8241360                eflags 0x202              [ IF ]
* rcx 0x7ff78c93300f     140701192105999        r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c937050
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c93300f` goes into `rcx`. This is the address of `Tiny`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff78c93300f`. `rip` was `0x7ff78c9314ec` and is now `0x7ff78c9314f3`. The instruction is 7 bytes long (`48 8d 0d 1c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 633, line 130: `mov edx, 1`

*place 2: bytes of one thing*

```text
(gdb) x/i $rip
=> 0x7ff78c9314f3 <main+46>:    mov    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c9314f8     <main+51>
  rbx 0x7d89b0           8227248                r9  0x7dc0d0           8241360                eflags 0x202              [ IF ]
  rcx 0x7ff78c93300f     140701192105999        r10 0x7d0000           8192000                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c937050
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It puts the number `1` into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff78c9314f3` and is now `0x7ff78c9314f8`. The instruction is 5 bytes long (`ba 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 633, line 131: `mov r8d, 32`

*place 3: how many things*

```text
(gdb) x/i $rip
=> 0x7ff78c9314f8 <main+51>:    mov    r8d,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248              * r8  0x20               32                   * rip    0x7ff78c9314fe     <main+57>
  rbx 0x7d89b0           8227248                r9  0x7dc0d0           8241360                eflags 0x202              [ IF ]
  rcx 0x7ff78c93300f     140701192105999        r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c937050
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It puts the number 32 (in hex `0x20`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x20`. `rip` was `0x7ff78c9314f8` and is now `0x7ff78c9314fe`. The instruction is 6 bytes long (`41 b8 20 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 633, line 132: `mov r9, rbx`

*place 4: the file*

```text
(gdb) x/i $rip
=> 0x7ff78c9314fe <main+57>:    mov    r9,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x20               32                   * rip    0x7ff78c931501     <main+60>
  rbx 0x7d89b0           8227248              * r9  0x7d89b0           8227248                eflags 0x202              [ IF ]
  rcx 0x7ff78c93300f     140701192105999        r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c937050
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It copies 8 bytes from `rbx` into `r9`. The number is 8227248 (in hex `0x7d89b0`). Before, `r9` held `0x7dc0d0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0x7dc0d0` and is now `0x7d89b0`. `rip` was `0x7ff78c9314fe` and is now `0x7ff78c931501`. The instruction is 3 bytes long (`49 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 633, line 133: `call fwrite`

*write 32 bytes*

```text
(gdb) x/i $rip
=> 0x7ff78c931501 <main+60>:    call   0x7ff78c932888 <fwrite>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931506     <main+65>
  rbx 0x7d89b0           8227248              * r9  0x7dd3f0           8246256                eflags 0x202              [ IF ]
* rcx 0x5ffdc0           6290880              * r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x10000            65536                * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c93300f
0x5ffe60:    0x0000000000000001    0x0000000000000020
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It calls a function that we did not write: `fwrite`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7d89b0` and is now `0x20`. `rcx` was `0x7ff78c93300f` and is now `0x5ffdc0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x20` and is now `0x7ffffffffffffffc`. `r9` was `0x7d89b0` and is now `0x7dd3f0`. `r10` was `0x7d0000` and is now `0x7ffd15eb0000`. `r11` was `0x5ffd20` and is now `0x1`. `rip` was `0x7ff78c931501` and is now `0x7ff78c931506`. The instruction is 5 bytes long (`e8 82 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 633, line 134: `mov rcx, rbx`

*load the file*

```text
(gdb) x/i $rip
=> 0x7ff78c931506 <main+65>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931509     <main+68>
  rbx 0x7d89b0           8227248                r9  0x7dd3f0           8246256                eflags 0x202              [ IF ]
* rcx 0x7d89b0           8227248                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c93300f
0x5ffe60:    0x0000000000000001    0x0000000000000020
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 8227248 (in hex `0x7d89b0`). Before, `rcx` held `0x5ffdc0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x7d89b0`. `rip` was `0x7ff78c931506` and is now `0x7ff78c931509`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 633, line 135: `call fclose`

*close it*

```text
(gdb) x/i $rip
=> 0x7ff78c931509 <main+68>:    call   0x7ff78c932870 <fclose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93150e     <main+73>
  rbx 0x7d89b0           8227248              * r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x5ffe00           6290944              * r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c93300f
0x5ffe60:    0x0000000000000001    0x0000000000000020
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It calls a function that we did not write: `fclose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rcx` was `0x7d89b0` and is now `0x5ffe00`. `r9` was `0x7dd3f0` and is now `0x0`. `r10` was `0x7ffd15eb0000` and is now `0x0`. `r11` was `0x1` and is now `0x246`. `rip` was `0x7ff78c931509` and is now `0x7ff78c93150e`. The instruction is 5 bytes long (`e8 62 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 633, line 136: `lea rcx, [Name_File]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff78c93150e <main+73>:    lea    rcx,[rip+0x1aeb]        # 0x7ff78c933000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931515     <main+80>
  rbx 0x7d89b0           8227248                r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff78c933000     140701192105984        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c93300f
0x5ffe60:    0x0000000000000001    0x0000000000000020
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c933000` goes into `rcx`. This is the address of `Name_File`.
- **Registers:**  `rcx` was `0x5ffe00` and is now `0x7ff78c933000`. `rip` was `0x7ff78c93150e` and is now `0x7ff78c931515`. The instruction is 7 bytes long (`48 8d 0d eb 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 633, line 137: `lea rdx, [Mode_Read]`

*load address of the way*

```text
(gdb) x/i $rip
=> 0x7ff78c931515 <main+80>:    lea    rdx,[rip+0x1af0]        # 0x7ff78c93300c <Mode_Read>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93151c     <main+87>
  rbx 0x7d89b0           8227248                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff78c933000     140701192105984        r10 0x0                0                      cs     0x33               51
* rdx 0x7ff78c93300c     140701192105996        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00007ff78c93300f
0x5ffe60:    0x0000000000000001    0x0000000000000020
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c93300c` goes into `rdx`. This is the address of `Mode_Read`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff78c93300c`. `rip` was `0x7ff78c931515` and is now `0x7ff78c93151c`. The instruction is 7 bytes long (`48 8d 15 f0 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 633, line 138: `call fopen`

*open the file*

```text
(gdb) x/i $rip
=> 0x7ff78c93151c <main+87>:    call   0x7ff78c932878 <fopen>
(gdb) nexti
(gdb) info registers
* rax 0x7d89b0           8227248                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931521     <main+92>
  rbx 0x7d89b0           8227248              * r9  0x7dc0d0           8241360              * eflags 0x206              [ PF IF ]
* rcx 0x1                1                    * r10 0x7d0000           8192000                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It calls a function that we did not write: `fopen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 8227248 (in hex `0x7d89b0`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7d89b0`. `rcx` was `0x7ff78c933000` and is now `0x1`. `rdx` was `0x7ff78c93300c` and is now `0x10000`. `r9` was `0x0` and is now `0x7dc0d0`. `r10` was `0x0` and is now `0x7d0000`. `r11` was `0x246` and is now `0x5ffd20`. `rip` was `0x7ff78c93151c` and is now `0x7ff78c931521`. The instruction is 5 bytes long (`e8 57 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 633, line 139: `cmp rax, 0`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff78c931521 <main+92>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931525     <main+96>
  rbx 0x7d89b0           8227248                r9  0x7dc0d0           8241360              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** `cmp` compares `rax`, which holds 8227248 (in hex `0x7d89b0`), with the number `0`. Secretly it subtracts: 8227248 − 0 = 8227248. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c931521` and is now `0x7ff78c931525`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 633, line 140: `je .main_No_File`

*no, say it*

```text
(gdb) x/i $rip
=> 0x7ff78c931525 <main+96>:    je     0x7ff78c93156b <main.main_No_File>
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931527     <main+98>
  rbx 0x7d89b0           8227248                r9  0x7dc0d0           8241360                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff78c931525` and is now `0x7ff78c931527`. The instruction is 2 bytes long (`74 44`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 633, line 141: `mov rbx, rax`

*keep the file*

```text
(gdb) x/i $rip
=> 0x7ff78c931527 <main+98>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93152a     <main+101>
  rbx 0x7d89b0           8227248                r9  0x7dc0d0           8241360                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 8227248 (in hex `0x7d89b0`). The same number was already there, so nothing looks different, but the copy did happen. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff78c931527` and is now `0x7ff78c93152a`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 633, line 142: `xor r12d, r12d`

*begin at place 0*

```text
(gdb) x/i $rip
=> 0x7ff78c93152a <main+101>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93152d     <main.main_Next>
  rbx 0x7d89b0           8227248                r9  0x7dc0d0           8241360              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `1`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff78c93152a` and is now `0x7ff78c93152d`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 633, line 144: `lea rcx, [Row]`

*place 1: address in memory*

```text
(gdb) x/i $rip
=> 0x7ff78c93152d <main.main_Next>:    lea    rcx,[rip+0x5afc]        # 0x7ff78c937030 <Row>
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931534     <main.main_Next+7>
  rbx 0x7d89b0           8227248                r9  0x7dc0d0           8241360                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff78c937030     140701192122416        r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c937030` goes into `rcx`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff78c937030`. `rip` was `0x7ff78c93152d` and is now `0x7ff78c931534`. The instruction is 7 bytes long (`48 8d 0d fc 5a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 633, line 145: `mov edx, 1`

*place 2: bytes of one thing*

```text
(gdb) x/i $rip
=> 0x7ff78c931534 <main.main_Next+7>:    mov    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931539     <main.main_Next+12>
  rbx 0x7d89b0           8227248                r9  0x7dc0d0           8241360                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff78c937030     140701192122416        r10 0x7d0000           8192000                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It puts the number `1` into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff78c931534` and is now `0x7ff78c931539`. The instruction is 5 bytes long (`ba 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 633, line 146: `mov r8d, ROW`

*place 3: how many things*

```text
(gdb) x/i $rip
=> 0x7ff78c931539 <main.main_Next+12>:    mov    r8d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248              * r8  0x8                8                    * rip    0x7ff78c93153f     <main.main_Next+18>
  rbx 0x7d89b0           8227248                r9  0x7dc0d0           8241360                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff78c937030     140701192122416        r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It puts the number `8` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x8`. `rip` was `0x7ff78c931539` and is now `0x7ff78c93153f`. The instruction is 6 bytes long (`41 b8 08 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 633, line 147: `mov r9, rbx`

*place 4: the file*

```text
(gdb) x/i $rip
=> 0x7ff78c93153f <main.main_Next+18>:    mov    r9,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7d89b0           8227248                r8  0x8                8                    * rip    0x7ff78c931542     <main.main_Next+21>
  rbx 0x7d89b0           8227248              * r9  0x7d89b0           8227248                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff78c937030     140701192122416        r10 0x7d0000           8192000                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffd20           6290720                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It copies 8 bytes from `rbx` into `r9`. The number is 8227248 (in hex `0x7d89b0`). Before, `r9` held `0x7dc0d0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0x7dc0d0` and is now `0x7d89b0`. `rip` was `0x7ff78c93153f` and is now `0x7ff78c931542`. The instruction is 3 bytes long (`49 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 633, line 148: `call fread`

*read one row*

```text
(gdb) x/i $rip
=> 0x7ff78c931542 <main.main_Next+21>:    call   0x7ff78c932880 <fread>
(gdb) nexti
(gdb) info registers
* rax 0x8                8                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931547     <main.main_Next+26>
  rbx 0x7d89b0           8227248              * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x10000            65536                * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It calls a function that we did not write: `fread`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7d89b0` and is now `0x8`. `rcx` was `0x7ff78c937030` and is now `0x0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x8` and is now `0x7ffffffffffffffc`. `r9` was `0x7d89b0` and is now `0x0`. `r10` was `0x7d0000` and is now `0x7ffd15eb0000`. `r11` was `0x5ffd20` and is now `0x246`. `rip` was `0x7ff78c931542` and is now `0x7ff78c931547`. The instruction is 5 bytes long (`e8 39 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 633, line 149: `cmp eax, ROW`

*was it a whole row?*

```text
(gdb) x/i $rip
=> 0x7ff78c931547 <main.main_Next+26>:    cmp    eax,0x8
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93154a     <main.main_Next+29>
  rbx 0x7d89b0           8227248                r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** `cmp` compares `eax`, which holds `8`, with the number `8`. Secretly it subtracts: 8 − 8 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c931547` and is now `0x7ff78c93154a`. The instruction is 3 bytes long (`83 f8 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 633, line 150: `jne .main_Close`

*no, that is the end*

```text
(gdb) x/i $rip
=> 0x7ff78c93154a <main.main_Next+29>:    jne    0x7ff78c931561 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93154c     <main.main_Next+31>
  rbx 0x7d89b0           8227248                r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff78c93154a` and is now `0x7ff78c93154c`. The instruction is 2 bytes long (`75 15`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 633, line 151: `lea rcx, [Row]`

*load address of the row*

```text
(gdb) x/i $rip
=> 0x7ff78c93154c <main.main_Next+31>:    lea    rcx,[rip+0x5add]        # 0x7ff78c937030 <Row>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931553     <main.main_Next+38>
  rbx 0x7d89b0           8227248                r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff78c937030     140701192122416        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c937030` goes into `rcx`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff78c937030`. `rip` was `0x7ff78c93154c` and is now `0x7ff78c931553`. The instruction is 7 bytes long (`48 8d 0d dd 5a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 633, line 152: `mov edx, r12d`

*load the place*

```text
(gdb) x/i $rip
=> 0x7ff78c931553 <main.main_Next+38>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931556     <main.main_Next+41>
  rbx 0x7d89b0           8227248                r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff78c937030     140701192122416        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff78c937050    0x00007ff78c9310c9
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff78c931553` and is now `0x7ff78c931556`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 633, line 153: `call Show_Row`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff78c931556 <main.main_Next+41>:    call   0x7ff78c931450 <Show_Row.Show_Row_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931450     <Show_Row.Show_Row_…
  rbx 0x7d89b0           8227248                r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff78c937030     140701192122416        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff78c93155b    0x00000000007d89b0
0x5ffe58:    0x00000000007d89b0    0x0000000000000001
0x5ffe68:    0x00000000007d89b0    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff78c937050
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff78c93155b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Row`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff78c931556` and is now `0x7ff78c931450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `5b 15 93 8c f7 7f 00 00`. As a number that is `0x7ff78c93155b`.

#### Step 34 of 633, line 75: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff78c931450 <Show_Row.Show_Row_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931451     <Show_Row.Show_Row_…
  rbx 0x7d89b0           8227248                r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff78c937030     140701192122416        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
0x5ffe50:    0x00000000007d89b0    0x00000000007d89b0
0x5ffe60:    0x0000000000000001    0x00000000007d89b0
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 8227248 (in hex `0x7d89b0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff78c931450` and is now `0x7ff78c931451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `b0 89 7d 00 00 00 00 00`. As a number that is 8227248 (in hex `0x7d89b0`).

#### Step 35 of 633, line 76: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff78c931451 <Show_Row.Show_Row_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931453     <Show_Row.Show_Row_…
  rbx 0x7d89b0           8227248                r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff78c937030     140701192122416        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000000    0x00000000007d89b0
0x5ffe48:    0x00007ff78c93155b    0x00000000007d89b0
0x5ffe58:    0x00000000007d89b0    0x0000000000000001
0x5ffe68:    0x00000000007d89b0    0x00000000005ffea0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe40` becomes `0x5ffe38`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff78c931451` and is now `0x7ff78c931453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 36 of 633, line 77: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff78c931453 <Show_Row.Show_Row_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931457     <Show_Row.Show_Row_…
  rbx 0x7d89b0           8227248                r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x7ff78c937030     140701192122416        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000001
0x5ffe20:    0x0000000000000030    0x00000000005ffe01
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 40 = 6290960 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe10`. `rip` was `0x7ff78c931453` and is now `0x7ff78c931457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 37 of 633, line 78: `mov rbx, rcx`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff78c931457 <Show_Row.Show_Row_Push_Registers+7>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93145a     <Show_Row.Show_Row_…
* rbx 0x7ff78c937030     140701192122416        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff78c937030     140701192122416        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000001
0x5ffe20:    0x0000000000000030    0x00000000005ffe01
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is `0x7ff78c937030`. Before, `rbx` held `0x7d89b0`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7d89b0` and is now `0x7ff78c937030`. `rip` was `0x7ff78c931457` and is now `0x7ff78c93145a`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 633, line 79: `lea rcx, [Form_Place]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff78c93145a <Show_Row.Show_Row_Push_Registers+10>:    lea    rcx,[rip+0x1bce]        # 0x7ff78c93302f <Form_Place>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931461     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff78c93302f     140701192106031        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000001
0x5ffe20:    0x0000000000000030    0x00000000005ffe01
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c93302f` goes into `rcx`. This is the address of `Form_Place`.
- **Registers:**  `rcx` was `0x7ff78c937030` and is now `0x7ff78c93302f`. `rip` was `0x7ff78c93145a` and is now `0x7ff78c931461`. The instruction is 7 bytes long (`48 8d 0d ce 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 633, line 80: `call printf`

*show the place*

```text
(gdb) x/i $rip
=> 0x7ff78c931461 <Show_Row.Show_Row_Push_Registers+17>:    call   0x7ff78c9326e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931466     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784              * r10 0x5ffa2f           6289967                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x8` and is now `0x6`. `rcx` was `0x7ff78c93302f` and is now `0x5ffd60`. `rdx` was `0x0` and is now `0x10000`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x7ffd15eb0000` and is now `0x5ffa2f`. `r11` was `0x246` and is now `0x5ffc60`. `rip` was `0x7ff78c931461` and is now `0x7ff78c931466`. The instruction is 5 bytes long (`e8 7a 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 633, line 81: `xor r12d, r12d`

*begin with byte 0*

```text
(gdb) x/i $rip
=> 0x7ff78c931466 <Show_Row.Show_Row_Push_Registers+22>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931469     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff78c931466` and is now `0x7ff78c931469`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 633, line 83: `lea rcx, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff78c931469 <Show_Row.Show_Row_Hex>:    lea    rcx,[rip+0x1bc6]        # 0x7ff78c933036 <Form_Byte>
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931470     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c933036` goes into `rcx`. This is the address of `Form_Byte`.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0x7ff78c933036`. `rip` was `0x7ff78c931469` and is now `0x7ff78c931470`. The instruction is 7 bytes long (`48 8d 0d c6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 633, line 84: `movzx edx, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff78c931470 <Show_Row.Show_Row_Hex+7>:    movzx  edx,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x7ff78c937030
0x7ff78c937030 <Row>:    0x50
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931475     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2f           6289967                cs     0x33               51
* rdx 0x50               80                     r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
(gdb) x/1xb 0x7ff78c937030
0x7ff78c937030 <Row>:    0x50
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff78c937030` and `r12` holds `0`. It calculates `rbx+r12` and gets `0x7ff78c937030`. It takes the small number 80 (in hex `0x50`) from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 80 (in hex `0x50`).
- **Registers:**  `rdx` was `0x10000` and is now `0x50`. `rip` was `0x7ff78c931470` and is now `0x7ff78c931475`. The instruction is 5 bytes long (`42 0f b6 14 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff78c937030`: `50`. The lowest byte stands first. Reading does not change them.

#### Step 43 of 633, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff78c931475 <Show_Row.Show_Row_Hex+12>:    call   0x7ff78c9326e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147a     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784              * r10 0x5ffa2e           6289966                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000050
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x6` and is now `0x3`. `rcx` was `0x7ff78c933036` and is now `0x5ffd60`. `rdx` was `0x50` and is now `0x10000`. `r10` was `0x5ffa2f` and is now `0x5ffa2e`. `rip` was `0x7ff78c931475` and is now `0x7ff78c93147a`. The instruction is 5 bytes long (`e8 66 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 633, line 86: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff78c93147a <Show_Row.Show_Row_Hex+17>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147d     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000050
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `r12d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff78c93147a` and is now `0x7ff78c93147d`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 633, line 87: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff78c93147d <Show_Row.Show_Row_Hex+20>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931481     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000050
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `cmp` compares `r12d`, which holds `1`, with the number `8`. Secretly it subtracts: 1 − 8 = -7. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c93147d` and is now `0x7ff78c931481`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 633, line 88: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff78c931481 <Show_Row.Show_Row_Hex+24>:    jl     0x7ff78c931469 <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931469     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000050
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff78c931481` and is now `0x7ff78c931469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 633, line 83: `lea rcx, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff78c931469 <Show_Row.Show_Row_Hex>:    lea    rcx,[rip+0x1bc6]        # 0x7ff78c933036 <Form_Byte>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931470     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000050
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c933036` goes into `rcx`. This is the address of `Form_Byte`.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0x7ff78c933036`. `rip` was `0x7ff78c931469` and is now `0x7ff78c931470`. The instruction is 7 bytes long (`48 8d 0d c6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 633, line 84: `movzx edx, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff78c931470 <Show_Row.Show_Row_Hex+7>:    movzx  edx,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x7ff78c937031
0x7ff78c937031 <Row+1>:    0x57
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931475     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2e           6289966                cs     0x33               51
* rdx 0x57               87                     r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000050
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
(gdb) x/1xb 0x7ff78c937031
0x7ff78c937031 <Row+1>:    0x57
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff78c937030` and `r12` holds `1`. It calculates `rbx+r12` and gets `0x7ff78c937031`. It takes the small number 87 (in hex `0x57`) from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 87 (in hex `0x57`).
- **Registers:**  `rdx` was `0x10000` and is now `0x57`. `rip` was `0x7ff78c931470` and is now `0x7ff78c931475`. The instruction is 5 bytes long (`42 0f b6 14 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff78c937031`: `57`. The lowest byte stands first. Reading does not change them.

#### Step 49 of 633, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff78c931475 <Show_Row.Show_Row_Hex+12>:    call   0x7ff78c9326e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147a     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000057
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff78c933036` and is now `0x5ffd60`. `rdx` was `0x57` and is now `0x10000`. `rip` was `0x7ff78c931475` and is now `0x7ff78c93147a`. The instruction is 5 bytes long (`e8 66 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 633, line 86: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff78c93147a <Show_Row.Show_Row_Hex+17>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147d     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000057
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `r12d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x7ff78c93147a` and is now `0x7ff78c93147d`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 633, line 87: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff78c93147d <Show_Row.Show_Row_Hex+20>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931481     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000057
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `cmp` compares `r12d`, which holds `2`, with the number `8`. Secretly it subtracts: 2 − 8 = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c93147d` and is now `0x7ff78c931481`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 633, line 88: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff78c931481 <Show_Row.Show_Row_Hex+24>:    jl     0x7ff78c931469 <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931469     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000057
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff78c931481` and is now `0x7ff78c931469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 633, line 83: `lea rcx, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff78c931469 <Show_Row.Show_Row_Hex>:    lea    rcx,[rip+0x1bc6]        # 0x7ff78c933036 <Form_Byte>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931470     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000057
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c933036` goes into `rcx`. This is the address of `Form_Byte`.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0x7ff78c933036`. `rip` was `0x7ff78c931469` and is now `0x7ff78c931470`. The instruction is 7 bytes long (`48 8d 0d c6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 633, line 84: `movzx edx, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff78c931470 <Show_Row.Show_Row_Hex+7>:    movzx  edx,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x7ff78c937032
0x7ff78c937032 <Row+2>:    0x41
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931475     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2e           6289966                cs     0x33               51
* rdx 0x41               65                     r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000057
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
(gdb) x/1xb 0x7ff78c937032
0x7ff78c937032 <Row+2>:    0x41
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff78c937030` and `r12` holds `2`. It calculates `rbx+r12` and gets `0x7ff78c937032`. It takes the small number 65 (in hex `0x41`) from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 65 (in hex `0x41`).
- **Registers:**  `rdx` was `0x10000` and is now `0x41`. `rip` was `0x7ff78c931470` and is now `0x7ff78c931475`. The instruction is 5 bytes long (`42 0f b6 14 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff78c937032`: `41`. The lowest byte stands first. Reading does not change them.

#### Step 55 of 633, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff78c931475 <Show_Row.Show_Row_Hex+12>:    call   0x7ff78c9326e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147a     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000041
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff78c933036` and is now `0x5ffd60`. `rdx` was `0x41` and is now `0x10000`. `rip` was `0x7ff78c931475` and is now `0x7ff78c93147a`. The instruction is 5 bytes long (`e8 66 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 633, line 86: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff78c93147a <Show_Row.Show_Row_Hex+17>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147d     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                    * r12 0x3                3                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000041
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `r12d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r12` was `0x2` and is now `0x3`. `rip` was `0x7ff78c93147a` and is now `0x7ff78c93147d`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 633, line 87: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff78c93147d <Show_Row.Show_Row_Hex+20>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931481     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000041
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `cmp` compares `r12d`, which holds `3`, with the number `8`. Secretly it subtracts: 3 − 8 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c93147d` and is now `0x7ff78c931481`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 633, line 88: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff78c931481 <Show_Row.Show_Row_Hex+24>:    jl     0x7ff78c931469 <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931469     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000041
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff78c931481` and is now `0x7ff78c931469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 633, line 83: `lea rcx, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff78c931469 <Show_Row.Show_Row_Hex>:    lea    rcx,[rip+0x1bc6]        # 0x7ff78c933036 <Form_Byte>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931470     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000041
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c933036` goes into `rcx`. This is the address of `Form_Byte`.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0x7ff78c933036`. `rip` was `0x7ff78c931469` and is now `0x7ff78c931470`. The instruction is 7 bytes long (`48 8d 0d c6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 633, line 84: `movzx edx, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff78c931470 <Show_Row.Show_Row_Hex+7>:    movzx  edx,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x7ff78c937033
0x7ff78c937033 <Row+3>:    0x44
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931475     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2e           6289966                cs     0x33               51
* rdx 0x44               68                     r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000041
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
(gdb) x/1xb 0x7ff78c937033
0x7ff78c937033 <Row+3>:    0x44
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff78c937030` and `r12` holds `3`. It calculates `rbx+r12` and gets `0x7ff78c937033`. It takes the small number 68 (in hex `0x44`) from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 68 (in hex `0x44`).
- **Registers:**  `rdx` was `0x10000` and is now `0x44`. `rip` was `0x7ff78c931470` and is now `0x7ff78c931475`. The instruction is 5 bytes long (`42 0f b6 14 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff78c937033`: `44`. The lowest byte stands first. Reading does not change them.

#### Step 61 of 633, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff78c931475 <Show_Row.Show_Row_Hex+12>:    call   0x7ff78c9326e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147a     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000044
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff78c933036` and is now `0x5ffd60`. `rdx` was `0x44` and is now `0x10000`. `rip` was `0x7ff78c931475` and is now `0x7ff78c93147a`. The instruction is 5 bytes long (`e8 66 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 633, line 86: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff78c93147a <Show_Row.Show_Row_Hex+17>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147d     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000044
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `r12d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r12` was `0x3` and is now `0x4`. `rip` was `0x7ff78c93147a` and is now `0x7ff78c93147d`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 633, line 87: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff78c93147d <Show_Row.Show_Row_Hex+20>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931481     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000044
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `cmp` compares `r12d`, which holds `4`, with the number `8`. Secretly it subtracts: 4 − 8 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c93147d` and is now `0x7ff78c931481`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 633, line 88: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff78c931481 <Show_Row.Show_Row_Hex+24>:    jl     0x7ff78c931469 <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931469     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000044
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff78c931481` and is now `0x7ff78c931469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 633, line 83: `lea rcx, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff78c931469 <Show_Row.Show_Row_Hex>:    lea    rcx,[rip+0x1bc6]        # 0x7ff78c933036 <Form_Byte>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931470     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2e           6289966                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000044
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c933036` goes into `rcx`. This is the address of `Form_Byte`.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0x7ff78c933036`. `rip` was `0x7ff78c931469` and is now `0x7ff78c931470`. The instruction is 7 bytes long (`48 8d 0d c6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 633, line 84: `movzx edx, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff78c931470 <Show_Row.Show_Row_Hex+7>:    movzx  edx,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x7ff78c937034
0x7ff78c937034 <Row+4>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931475     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2e           6289966                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000044
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
(gdb) x/1xb 0x7ff78c937034
0x7ff78c937034 <Row+4>:    0x01
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff78c937030` and `r12` holds `4`. It calculates `rbx+r12` and gets `0x7ff78c937034`. It takes the small number `1` from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff78c931470` and is now `0x7ff78c931475`. The instruction is 5 bytes long (`42 0f b6 14 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff78c937034`: `01`. The lowest byte stands first. Reading does not change them.

#### Step 67 of 633, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff78c931475 <Show_Row.Show_Row_Hex+12>:    call   0x7ff78c9326e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147a     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784              * r10 0x5ffa2f           6289967                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000001
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff78c933036` and is now `0x5ffd60`. `rdx` was `0x1` and is now `0x10000`. `r10` was `0x5ffa2e` and is now `0x5ffa2f`. `rip` was `0x7ff78c931475` and is now `0x7ff78c93147a`. The instruction is 5 bytes long (`e8 66 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 633, line 86: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff78c93147a <Show_Row.Show_Row_Hex+17>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147d     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                    * r12 0x5                5                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000001
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `r12d` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `r12` was `0x4` and is now `0x5`. `rip` was `0x7ff78c93147a` and is now `0x7ff78c93147d`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 633, line 87: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff78c93147d <Show_Row.Show_Row_Hex+20>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931481     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000001
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `cmp` compares `r12d`, which holds `5`, with the number `8`. Secretly it subtracts: 5 − 8 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c93147d` and is now `0x7ff78c931481`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 633, line 88: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff78c931481 <Show_Row.Show_Row_Hex+24>:    jl     0x7ff78c931469 <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931469     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000001
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff78c931481` and is now `0x7ff78c931469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 633, line 83: `lea rcx, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff78c931469 <Show_Row.Show_Row_Hex>:    lea    rcx,[rip+0x1bc6]        # 0x7ff78c933036 <Form_Byte>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931470     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000001
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c933036` goes into `rcx`. This is the address of `Form_Byte`.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0x7ff78c933036`. `rip` was `0x7ff78c931469` and is now `0x7ff78c931470`. The instruction is 7 bytes long (`48 8d 0d c6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 633, line 84: `movzx edx, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff78c931470 <Show_Row.Show_Row_Hex+7>:    movzx  edx,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x7ff78c937035
0x7ff78c937035 <Row+5>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931475     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2f           6289967                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000001
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
(gdb) x/1xb 0x7ff78c937035
0x7ff78c937035 <Row+5>:    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff78c937030` and `r12` holds `5`. It calculates `rbx+r12` and gets `0x7ff78c937035`. It takes the small number `0` from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff78c931470` and is now `0x7ff78c931475`. The instruction is 5 bytes long (`42 0f b6 14 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff78c937035`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 73 of 633, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff78c931475 <Show_Row.Show_Row_Hex+12>:    call   0x7ff78c9326e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147a     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff78c933036` and is now `0x5ffd60`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff78c931475` and is now `0x7ff78c93147a`. The instruction is 5 bytes long (`e8 66 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 633, line 86: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff78c93147a <Show_Row.Show_Row_Hex+17>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147d     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                    * r12 0x6                6                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `r12d` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `r12` was `0x5` and is now `0x6`. `rip` was `0x7ff78c93147a` and is now `0x7ff78c93147d`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 633, line 87: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff78c93147d <Show_Row.Show_Row_Hex+20>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931481     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `cmp` compares `r12d`, which holds `6`, with the number `8`. Secretly it subtracts: 6 − 8 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c93147d` and is now `0x7ff78c931481`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 633, line 88: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff78c931481 <Show_Row.Show_Row_Hex+24>:    jl     0x7ff78c931469 <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931469     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff78c931481` and is now `0x7ff78c931469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 633, line 83: `lea rcx, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff78c931469 <Show_Row.Show_Row_Hex>:    lea    rcx,[rip+0x1bc6]        # 0x7ff78c933036 <Form_Byte>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931470     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c933036` goes into `rcx`. This is the address of `Form_Byte`.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0x7ff78c933036`. `rip` was `0x7ff78c931469` and is now `0x7ff78c931470`. The instruction is 7 bytes long (`48 8d 0d c6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 633, line 84: `movzx edx, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff78c931470 <Show_Row.Show_Row_Hex+7>:    movzx  edx,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x7ff78c937036
0x7ff78c937036 <Row+6>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931475     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2f           6289967                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
(gdb) x/1xb 0x7ff78c937036
0x7ff78c937036 <Row+6>:    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff78c937030` and `r12` holds `6`. It calculates `rbx+r12` and gets `0x7ff78c937036`. It takes the small number `0` from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff78c931470` and is now `0x7ff78c931475`. The instruction is 5 bytes long (`42 0f b6 14 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff78c937036`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 79 of 633, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff78c931475 <Show_Row.Show_Row_Hex+12>:    call   0x7ff78c9326e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147a     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff78c933036` and is now `0x5ffd60`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff78c931475` and is now `0x7ff78c93147a`. The instruction is 5 bytes long (`e8 66 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 80 of 633, line 86: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff78c93147a <Show_Row.Show_Row_Hex+17>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147d     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7                7                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `r12d` held `6`. `inc` adds 1, and now it holds `7`.
- **Registers:**  `r12` was `0x6` and is now `0x7`. `rip` was `0x7ff78c93147a` and is now `0x7ff78c93147d`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 633, line 87: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff78c93147d <Show_Row.Show_Row_Hex+20>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931481     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `cmp` compares `r12d`, which holds `7`, with the number `8`. Secretly it subtracts: 7 − 8 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c93147d` and is now `0x7ff78c931481`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 633, line 88: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff78c931481 <Show_Row.Show_Row_Hex+24>:    jl     0x7ff78c931469 <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931469     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff78c931481` and is now `0x7ff78c931469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 633, line 83: `lea rcx, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff78c931469 <Show_Row.Show_Row_Hex>:    lea    rcx,[rip+0x1bc6]        # 0x7ff78c933036 <Form_Byte>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931470     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff78c933036` goes into `rcx`. This is the address of `Form_Byte`.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0x7ff78c933036`. `rip` was `0x7ff78c931469` and is now `0x7ff78c931470`. The instruction is 7 bytes long (`48 8d 0d c6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 633, line 84: `movzx edx, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff78c931470 <Show_Row.Show_Row_Hex+7>:    movzx  edx,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x7ff78c937037
0x7ff78c937037 <Row+7>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931475     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff78c933036     140701192106038        r10 0x5ffa2f           6289967                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
(gdb) x/1xb 0x7ff78c937037
0x7ff78c937037 <Row+7>:    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff78c937030` and `r12` holds `7`. It calculates `rbx+r12` and gets `0x7ff78c937037`. It takes the small number `0` from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff78c931470` and is now `0x7ff78c931475`. The instruction is 5 bytes long (`42 0f b6 14 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff78c937037`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 85 of 633, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff78c931475 <Show_Row.Show_Row_Hex+12>:    call   0x7ff78c9326e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147a     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff78c933036` and is now `0x5ffd60`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff78c931475` and is now `0x7ff78c93147a`. The instruction is 5 bytes long (`e8 66 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 86 of 633, line 86: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff78c93147a <Show_Row.Show_Row_Hex+17>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93147d     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                    * r12 0x8                8                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `r12d` held `7`. `inc` adds 1, and now it holds `8`.
- **Registers:**  `r12` was `0x7` and is now `0x8`. `rip` was `0x7ff78c93147a` and is now `0x7ff78c93147d`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 633, line 87: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff78c93147d <Show_Row.Show_Row_Hex+20>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931481     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `cmp` compares `r12d`, which holds `8`, with the number `8`. Secretly it subtracts: 8 − 8 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c93147d` and is now `0x7ff78c931481`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 633, line 88: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff78c931481 <Show_Row.Show_Row_Hex+24>:    jl     0x7ff78c931469 <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931483     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff78c931481` and is now `0x7ff78c931483`. The instruction is 2 bytes long (`7c e6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 633, line 89: `mov ecx, ' '`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff78c931483 <Show_Row.Show_Row_Hex+26>:    mov    ecx,0x20
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931488     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x20               32                     r10 0x5ffa2f           6289967                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It puts the number 32 (in hex `0x20`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd60`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0x20`. `rip` was `0x7ff78c931483` and is now `0x7ff78c931488`. The instruction is 5 bytes long (`b9 20 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 633, line 90: `call putchar`

*leave a place free*

```text
(gdb) x/i $rip
=> 0x7ff78c931488 <Show_Row.Show_Row_Hex+31>:    call   0x7ff78c932890 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93148d     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416      * r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x20`. `rcx` was `0x20` and is now `0x5ffdc0`. `r9` was `0x2042` and is now `0x1`. `r10` was `0x5ffa2f` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff78c931488` and is now `0x7ff78c93148d`. The instruction is 5 bytes long (`e8 03 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 633, line 91: `xor r12d, r12d`

*begin with byte 0 again*

```text
(gdb) x/i $rip
=> 0x7ff78c93148d <Show_Row.Show_Row_Hex+36>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931490     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `8`.
- **Registers:**  `r12` was `0x8` and is now `0x0`. `rip` was `0x7ff78c93148d` and is now `0x7ff78c931490`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 633, line 93: `movzx eax, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff78c931490 <Show_Row.Show_Row_Letter>:    movzx  eax,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x7ff78c937030
0x7ff78c937030 <Row>:    0x50
(gdb) stepi
(gdb) info registers
* rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931495     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
(gdb) x/1xb 0x7ff78c937030
0x7ff78c937030 <Row>:    0x50
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff78c937030` and `r12` holds `0`. It calculates `rbx+r12` and gets `0x7ff78c937030`. It takes the small number 80 (in hex `0x50`) from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 80 (in hex `0x50`).
- **Registers:**  `rax` was `0x20` and is now `0x50`. `rip` was `0x7ff78c931490` and is now `0x7ff78c931495`. The instruction is 5 bytes long (`42 0f b6 04 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff78c937030`: `50`. The lowest byte stands first. Reading does not change them.

#### Step 93 of 633, line 94: `mov ecx, '.'`

*expect that it is no letter*

```text
(gdb) x/i $rip
=> 0x7ff78c931495 <Show_Row.Show_Row_Letter+5>:    mov    ecx,0x2e
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93149a     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
* rcx 0x2e               46                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It puts the number 46 (in hex `0x2e`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x2e`. `rip` was `0x7ff78c931495` and is now `0x7ff78c93149a`. The instruction is 5 bytes long (`b9 2e 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 633, line 95: `lea r10d, [rax-32]`

*the letters begin with 32*

```text
(gdb) x/i $rip
=> 0x7ff78c93149a <Show_Row.Show_Row_Letter+10>:    lea    r10d,[rax-0x20]
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c93149e     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x2e               46                   * r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds 80 (in hex `0x50`). The result 48 (in hex `0x30`) goes into `r10d`.
- **Registers:**  `r10` was `0x7ffd15fe9e80` and is now `0x30`. `rip` was `0x7ff78c93149a` and is now `0x7ff78c93149e`. The instruction is 4 bytes long (`44 8d 50 e0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 633, line 96: `cmp r10d, 95`

*and end before 127*

```text
(gdb) x/i $rip
=> 0x7ff78c93149e <Show_Row.Show_Row_Letter+14>:    cmp    r10d,0x5f
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c9314a2     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x1                1                    * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x2e               46                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `cmp` compares `r10d`, which holds 48 (in hex `0x30`), with the number 95 (in hex `0x5f`). Secretly it subtracts: 48 − 95 = -47. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c93149e` and is now `0x7ff78c9314a2`. The instruction is 4 bytes long (`41 83 fa 5f`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 633, line 97: `cmovb ecx, eax`

*take it if it is one*

```text
(gdb) x/i $rip
=> 0x7ff78c9314a2 <Show_Row.Show_Row_Letter+18>:    cmovb  ecx,eax
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c9314a5     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x1                1                      eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x50               80                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. The answer is yes, so it copies 80 (in hex `0x50`) from `eax` into `ecx`.
- **Registers:**  `rcx` was `0x2e` and is now `0x50`. `rip` was `0x7ff78c9314a2` and is now `0x7ff78c9314a5`. The instruction is 3 bytes long (`0f 42 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 633, line 98: `call putchar`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff78c9314a5 <Show_Row.Show_Row_Letter+21>:    call   0x7ff78c932890 <putchar>
(gdb) nexti
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c9314aa     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 80 (in hex `0x50`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x50` and is now `0x5ffdc0`. `r10` was `0x30` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff78c9314a5` and is now `0x7ff78c9314aa`. The instruction is 5 bytes long (`e8 e6 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 98 of 633, line 99: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff78c9314aa <Show_Row.Show_Row_Letter+26>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c9314ad     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `r12d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff78c9314aa` and is now `0x7ff78c9314ad`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 633, line 100: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff78c9314ad <Show_Row.Show_Row_Letter+29>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c9314b1     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x1                1                    * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** `cmp` compares `r12d`, which holds `1`, with the number `8`. Secretly it subtracts: 1 − 8 = -7. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff78c9314ad` and is now `0x7ff78c9314b1`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 633, line 101: `jl .Show_Row_Letter`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff78c9314b1 <Show_Row.Show_Row_Letter+33>:    jl     0x7ff78c931490 <Show_Row.Show_Row_Letter>
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff78c931490     <Show_Row.Show_Row_…
  rbx 0x7ff78c937030     140701192122416        r9  0x1                1                      eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7dc090           8241296                es     0x2b               43
  rbp 0x7ff78c937058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x7dc020           8241184                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000007d89b0    0x0000000000000000
0x5ffe20:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe30:    0x00000000007d89b0    0x0000000000000000
0x5ffe40:    0x00000000007d89b0    0x00007ff78c93155b
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Letter`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff78c9314b1` and is now `0x7ff78c931490`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 100 of the 633 steps of `hexdump`.** You find all of them in the extra book [40-files.pdf](../textbook/steps/40-files.pdf).

---

## More Programs

The extra book [40-files.pdf](../textbook/steps/40-files.pdf) shows the steps of the other programs of this chapter, too: `best` (114), `broken` (31), `copy` (120), `fixed` (33), `level` (530), `order` (17), `words` (734).

[Back to Week 54](WEEK054.md)
