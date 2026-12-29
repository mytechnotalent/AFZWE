# Week 48a: Every Line and Every Step in GDB

This is the second notebook of [Week 48](WEEK048.md), *Text: ASCII, UTF-8, UTF-16 and Numbers as Letters*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `to_text.asm`: the source code

```nasm
;
; FILE: to_text.asm
;
; DESCRIPTION:
; Turns a number into text, without printf.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Number:
  dd        45210                                               ; number to show

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Digits:
  resb      16                                                  ; room for the digits
Digits_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes a number as decimal digits.
;
; @details The digits come out in the wrong order, so it writes from the end.
;
; @param   ecx  the number
; @param   rdx  address behind the last place
; @retval  rax  address of the first digit
;
To_Text:
.To_Text_Start:
  mov       eax, ecx                                            ; load the number
  mov       r10, rdx                                            ; begin behind the last place
  mov       r11d, 10                                            ; load the divisor
  dec       r10                                                 ; go one place back
  mov       byte [r10], 0                                       ; the text ends here
.To_Text_Next:
  xor       edx, edx                                            ; clear the upper half
  div       r11d                                                ; take the last digit off
  add       edx, '0'                                            ; make it a letter
  dec       r10                                                 ; go one place back
  mov       [r10], dl                                           ; store the letter
  cmp       eax, 0                                              ; is anything left?
  jne       .To_Text_Next                                       ; yes, go on
  mov       rax, r10                                            ; the text begins here
  ret                                                           ; return to caller

;
; @brief   Shows a number as text.
;
; @details puts knows nothing about numbers.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, [Number]                                       ; load the number
  lea       rdx, [Digits_End]                                   ; load address behind the room
  call      To_Text                                             ; make a text
  mov       rcx, rax                                            ; load address of the text
  call      puts                                                ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 12       | `default rel`           | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern puts`           | `puts` is not in this file. The linker finds it in a library. |
| 16       | `global main`           | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`         | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Number:`               | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 24       | `dd 45210`              | It writes a number into memory. `dd` means 4 bytes for each number. |
| 30       | `section .bss`          | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 31       | `Digits:`               | A name for the memory that follows. In the code, `Digits` is the address of its first byte, and `[Digits]` is what lies there. |
| 32       | `resb 16`               | It reserves room in memory: `16` times 1 byte. It is 0 when the program starts. |
| 33       | `Digits_End:`           | A name for the memory that follows. In the code, `Digits_End` is the address of its first byte, and `[Digits_End]` is what lies there. |
| 39       | `section .text`         | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 50       | `To_Text:`              | The function `To_Text` begins here. What it does: Writes a number as decimal digits. |
| 51       | `.To_Text_Start:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Text_Start`. |
| 52       | `mov eax, ecx`          | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 53       | `mov r10, rdx`          | It copies the number in `rdx` into `r10`. `rdx` keeps its number, the old number in `r10` is gone. No flag changes. |
| 54       | `mov r11d, 10`          | It puts the number 10 into `r11d`. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 55       | `dec r10`               | It subtracts 1 from `r10` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 56       | `mov byte [r10], 0`     | It copies the number 0 into the memory at the address in `r10` (1 byte). The old number there is gone. No flag changes. |
| 57       | `.To_Text_Next:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Text_Next`. |
| 58       | `xor edx, edx`          | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 59       | `div r11d`              | It divides the number in `edx` and `eax` together by the number in `r11d`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 60       | `add edx, '0'`          | It adds the letter 0 (code 48) to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 61       | `dec r10`               | It subtracts 1 from `r10` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 62       | `mov [r10], dl`         | It copies the number in `dl` into the memory at the address in `r10` (1 byte). The old number there is gone. No flag changes. |
| 63       | `cmp eax, 0`            | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 64       | `jne .To_Text_Next`     | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.To_Text_Next`. If no, it simply goes on with the next line. |
| 65       | `mov rax, r10`          | It copies the number in `r10` into `rax`. `r10` keeps its number, the old number in `rax` is gone. No flag changes. |
| 66       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 76       | `main:`                 | The function `main` begins here. What it does: Shows a number as text. |
| 77       | `.main_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 78       | `sub rsp, 40`           | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 79       | `mov ecx, [Number]`     | It goes to the memory at the place that is called `Number`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 80       | `lea rdx, [Digits_End]` | It works out the address of `Digits_End` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `call To_Text`          | It calls the function `To_Text`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `To_Text`. When `To_Text` is done, its `ret` comes back to the next line. What `To_Text` does: Writes a number as decimal digits. |
| 82       | `mov rcx, rax`          | It copies the number in `rax` into `rcx`. `rax` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 83       | `call puts`             | It calls the function `puts`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `puts`. When `puts` is done, its `ret` comes back to the next line. What `puts` does: writes one line of text. |
| 84       | `.main_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 85       | `xor eax, eax`          | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 86       | `add rsp, 40`           | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 87       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `to_text` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK048
PS> nasm -f win64 to_text.asm
PS> gcc to_text.obj -o to_text.exe
PS> gdb -q .\to_text.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff765921479 in main ()
(gdb) x/i $rip
=> 0x7ff765921479 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 48 to_text
```

#### Step 1 of 51, line 78: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff765921479 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff765927190     140700537745808        r8  0x6671e0           6713824              * rip    0x7ff76592147d     <main+4>
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x52d4cbe03c48     91073907014728         cs     0x33               51
  rdx 0x65def0           6676208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff765927050
0x5ffe80:    0x0000000000000001    0x00007ff7659210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff765921479` and is now `0x7ff76592147d`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 51, line 79: `mov ecx, [Number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff76592147d <main+4>:    mov    ecx,DWORD PTR [rip+0x1b7d]        # 0x7ff765923000 <__data_start__>
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff765927190     140700537745808        r8  0x6671e0           6713824              * rip    0x7ff765921483     <main+10>
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x206              [ PF IF ]
* rcx 0xb09a             45210                  r10 0x52d4cbe03c48     91073907014728         cs     0x33               51
  rdx 0x65def0           6676208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff765927050
0x5ffe80:    0x0000000000000001    0x00007ff7659210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff765923000`. That is the place that we call `Number`. It copies 4 bytes from the memory at `[Number]` into `ecx`. The number is 45210 (in hex `0xb09a`). Before, `ecx` held `1`. That old number is gone now. The memory at `[Number]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0xb09a`. `rip` was `0x7ff76592147d` and is now `0x7ff765921483`. The instruction is 6 bytes long (`8b 0d 7d 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff765923000` (`Number`): `9a b0 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 45210 (in hex `0xb09a`).

#### Step 3 of 51, line 80: `lea rdx, [Digits_End]`

*load address behind the room*

```text
(gdb) x/i $rip
=> 0x7ff765921483 <main+10>:    lea    rdx,[rip+0x5bb6]        # 0x7ff765927040 <initialized>
(gdb) stepi
(gdb) info registers
  rax 0x7ff765927190     140700537745808        r8  0x6671e0           6713824              * rip    0x7ff76592148a     <main+17>
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                  r10 0x52d4cbe03c48     91073907014728         cs     0x33               51
* rdx 0x7ff765927040     140700537745472        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff765927050
0x5ffe80:    0x0000000000000001    0x00007ff7659210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff765927040` goes into `rdx`.
- **Registers:**  `rdx` was `0x65def0` and is now `0x7ff765927040`. `rip` was `0x7ff765921483` and is now `0x7ff76592148a`. The instruction is 7 bytes long (`48 8d 15 b6 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 51, line 81: `call To_Text`

*make a text*

```text
(gdb) x/i $rip
=> 0x7ff76592148a <main+17>:    call   0x7ff765921450 <To_Text.To_Text_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff765927190     140700537745808        r8  0x6671e0           6713824              * rip    0x7ff765921450     <To_Text.To_Text_St…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                  r10 0x52d4cbe03c48     91073907014728         cs     0x33               51
  rdx 0x7ff765927040     140700537745472        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff76592148f`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `To_Text`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff76592148a` and is now `0x7ff765921450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `8f 14 92 65 f7 7f 00 00`. As a number that is `0x7ff76592148f`.

#### Step 5 of 51, line 52: `mov eax, ecx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff765921450 <To_Text.To_Text_Start>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0xb09a             45210                  r8  0x6671e0           6713824              * rip    0x7ff765921452     <To_Text.To_Text_St…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                  r10 0x52d4cbe03c48     91073907014728         cs     0x33               51
  rdx 0x7ff765927040     140700537745472        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 45210 (in hex `0xb09a`). Before, `eax` held `0x65927190`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff765927190` and is now `0xb09a`. `rip` was `0x7ff765921450` and is now `0x7ff765921452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 51, line 53: `mov r10, rdx`

*begin behind the last place*

```text
(gdb) x/i $rip
=> 0x7ff765921452 <To_Text.To_Text_Start+2>:    mov    r10,rdx
(gdb) stepi
(gdb) info registers
  rax 0xb09a             45210                  r8  0x6671e0           6713824              * rip    0x7ff765921455     <To_Text.To_Text_St…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                * r10 0x7ff765927040     140700537745472        cs     0x33               51
  rdx 0x7ff765927040     140700537745472        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It copies 8 bytes from `rdx` into `r10`. The number is `0x7ff765927040`. Before, `r10` held `0x52d4cbe03c48`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x52d4cbe03c48` and is now `0x7ff765927040`. `rip` was `0x7ff765921452` and is now `0x7ff765921455`. The instruction is 3 bytes long (`49 89 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 51, line 54: `mov r11d, 10`

*load the divisor*

```text
(gdb) x/i $rip
=> 0x7ff765921455 <To_Text.To_Text_Start+5>:    mov    r11d,0xa
(gdb) stepi
(gdb) info registers
  rax 0xb09a             45210                  r8  0x6671e0           6713824              * rip    0x7ff76592145b     <To_Text.To_Text_St…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                  r10 0x7ff765927040     140700537745472        cs     0x33               51
  rdx 0x7ff765927040     140700537745472      * r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `r11d`. That fills 4 bytes. Before, `r11d` held `0x5ffe88`. That old number is gone now. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x5ffe88` and is now `0xa`. `rip` was `0x7ff765921455` and is now `0x7ff76592145b`. The instruction is 6 bytes long (`41 bb 0a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 51, line 55: `dec r10`

*go one place back*

```text
(gdb) x/i $rip
=> 0x7ff76592145b <To_Text.To_Text_Start+11>:    dec    r10
(gdb) stepi
(gdb) info registers
  rax 0xb09a             45210                  r8  0x6671e0           6713824              * rip    0x7ff76592145e     <To_Text.To_Text_St…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x216              [ PF AF IF ]
  rcx 0xb09a             45210                * r10 0x7ff76592703f     140700537745471        cs     0x33               51
  rdx 0x7ff765927040     140700537745472        r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `r10` held `0x7ff765927040`. `dec` subtracts 1, and now it holds `0x7ff76592703f`.
- **Registers:**  `r10` was `0x7ff765927040` and is now `0x7ff76592703f`. `rip` was `0x7ff76592145b` and is now `0x7ff76592145e`. The instruction is 3 bytes long (`49 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 51, line 56: `mov byte [r10], 0`

*the text ends here*

```text
(gdb) x/i $rip
=> 0x7ff76592145e <To_Text.To_Text_Start+14>:    mov    BYTE PTR [r10],0x0
(gdb) x/1xb 0x7ff76592703f
0x7ff76592703f <Digits+15>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb09a             45210                  r8  0x6671e0           6713824              * rip    0x7ff765921462     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x216              [ PF AF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703f     140700537745471        cs     0x33               51
  rdx 0x7ff765927040     140700537745472        r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/1xb 0x7ff76592703f
0x7ff76592703f <Digits+15>:    0x00
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff76592703f`. That is the address: `0x7ff76592703f`. It puts the number `0` into the memory at `[r10]`. That fills 1 byte. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff76592145e` and is now `0x7ff765921462`. The instruction is 4 bytes long (`41 c6 02 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff76592703f`: `00`. The same bytes stood there before, so nothing looks different.

#### Step 10 of 51, line 58: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff765921462 <To_Text.To_Text_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0xb09a             45210                  r8  0x6671e0           6713824              * rip    0x7ff765921464     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703f     140700537745471        cs     0x33               51
* rdx 0x0                0                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0x65927040`.
- **Registers:**  `rdx` was `0x7ff765927040` and is now `0x0`. `rip` was `0x7ff765921462` and is now `0x7ff765921464`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 51, line 59: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x7ff765921464 <To_Text.To_Text_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
* rax 0x11a9             4521                   r8  0x6671e0           6713824              * rip    0x7ff765921467     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703f     140700537745471        cs     0x33               51
  rdx 0x0                0                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 45210. It is divided by `r11d`, which is 10. Division gives two results: 45210 : 10 = 4521, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0xb09a` and is now `0x11a9`. `rip` was `0x7ff765921464` and is now `0x7ff765921467`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 51, line 60: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x7ff765921467 <To_Text.To_Text_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x11a9             4521                   r8  0x6671e0           6713824              * rip    0x7ff76592146a     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703f     140700537745471        cs     0x33               51
* rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `edx` held `0`. The processor calculates 0 + 48 = 48 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x30`. `rip` was `0x7ff765921467` and is now `0x7ff76592146a`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 51, line 61: `dec r10`

*go one place back*

```text
(gdb) x/i $rip
=> 0x7ff76592146a <To_Text.To_Text_Next+8>:    dec    r10
(gdb) stepi
(gdb) info registers
  rax 0x11a9             4521                   r8  0x6671e0           6713824              * rip    0x7ff76592146d     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x202              [ IF ]
  rcx 0xb09a             45210                * r10 0x7ff76592703e     140700537745470        cs     0x33               51
  rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `r10` held `0x7ff76592703f`. `dec` subtracts 1, and now it holds `0x7ff76592703e`.
- **Registers:**  `r10` was `0x7ff76592703f` and is now `0x7ff76592703e`. `rip` was `0x7ff76592146a` and is now `0x7ff76592146d`. The instruction is 3 bytes long (`49 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 51, line 62: `mov [r10], dl`

*store the letter*

```text
(gdb) x/i $rip
=> 0x7ff76592146d <To_Text.To_Text_Next+11>:    mov    BYTE PTR [r10],dl
(gdb) x/1xb 0x7ff76592703e
0x7ff76592703e <Digits+14>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x11a9             4521                   r8  0x6671e0           6713824              * rip    0x7ff765921470     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x202              [ IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703e     140700537745470        cs     0x33               51
  rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/1xb 0x7ff76592703e
0x7ff76592703e <Digits+14>:    0x30
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff76592703e`. That is the address: `0x7ff76592703e`. It copies 1 byte from `dl` into the memory at `[r10]`. The number is 48 (in hex `0x30`). Before, the memory at `[r10]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff76592146d` and is now `0x7ff765921470`. The instruction is 3 bytes long (`41 88 12`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff76592703e` were `00` and are now `30`. The lowest byte stands first.

#### Step 15 of 51, line 63: `cmp eax, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff765921470 <To_Text.To_Text_Next+14>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x11a9             4521                   r8  0x6671e0           6713824              * rip    0x7ff765921473     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703e     140700537745470        cs     0x33               51
  rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `cmp` compares `eax`, which holds 4521 (in hex `0x11a9`), with the number `0`. Secretly it subtracts: 4521 − 0 = 4521. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff765921470` and is now `0x7ff765921473`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 51, line 64: `jne .To_Text_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x7ff765921473 <To_Text.To_Text_Next+17>:    jne    0x7ff765921462 <To_Text.To_Text_Next>
(gdb) stepi
(gdb) info registers
  rax 0x11a9             4521                   r8  0x6671e0           6713824              * rip    0x7ff765921462     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703e     140700537745470        cs     0x33               51
  rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.To_Text_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff765921473` and is now `0x7ff765921462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 51, line 58: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff765921462 <To_Text.To_Text_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x11a9             4521                   r8  0x6671e0           6713824              * rip    0x7ff765921464     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703e     140700537745470        cs     0x33               51
* rdx 0x0                0                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 48 (in hex `0x30`).
- **Registers:**  `rdx` was `0x30` and is now `0x0`. `rip` was `0x7ff765921462` and is now `0x7ff765921464`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 51, line 59: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x7ff765921464 <To_Text.To_Text_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
* rax 0x1c4              452                    r8  0x6671e0           6713824              * rip    0x7ff765921467     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703e     140700537745470        cs     0x33               51
* rdx 0x1                1                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 4521. It is divided by `r11d`, which is 10. Division gives two results: 4521 : 10 = 452, remainder 1. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x11a9` and is now `0x1c4`. `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff765921464` and is now `0x7ff765921467`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 51, line 60: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x7ff765921467 <To_Text.To_Text_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x1c4              452                    r8  0x6671e0           6713824              * rip    0x7ff76592146a     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x202              [ IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703e     140700537745470        cs     0x33               51
* rdx 0x31               49                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `edx` held `1`. The processor calculates 1 + 48 = 49 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x1` and is now `0x31`. `rip` was `0x7ff765921467` and is now `0x7ff76592146a`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 51, line 61: `dec r10`

*go one place back*

```text
(gdb) x/i $rip
=> 0x7ff76592146a <To_Text.To_Text_Next+8>:    dec    r10
(gdb) stepi
(gdb) info registers
  rax 0x1c4              452                    r8  0x6671e0           6713824              * rip    0x7ff76592146d     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x202              [ IF ]
  rcx 0xb09a             45210                * r10 0x7ff76592703d     140700537745469        cs     0x33               51
  rdx 0x31               49                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `r10` held `0x7ff76592703e`. `dec` subtracts 1, and now it holds `0x7ff76592703d`.
- **Registers:**  `r10` was `0x7ff76592703e` and is now `0x7ff76592703d`. `rip` was `0x7ff76592146a` and is now `0x7ff76592146d`. The instruction is 3 bytes long (`49 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 51, line 62: `mov [r10], dl`

*store the letter*

```text
(gdb) x/i $rip
=> 0x7ff76592146d <To_Text.To_Text_Next+11>:    mov    BYTE PTR [r10],dl
(gdb) x/1xb 0x7ff76592703d
0x7ff76592703d <Digits+13>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1c4              452                    r8  0x6671e0           6713824              * rip    0x7ff765921470     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x202              [ IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703d     140700537745469        cs     0x33               51
  rdx 0x31               49                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/1xb 0x7ff76592703d
0x7ff76592703d <Digits+13>:    0x31
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff76592703d`. That is the address: `0x7ff76592703d`. It copies 1 byte from `dl` into the memory at `[r10]`. The number is 49 (in hex `0x31`). Before, the memory at `[r10]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff76592146d` and is now `0x7ff765921470`. The instruction is 3 bytes long (`41 88 12`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff76592703d` were `00` and are now `31`. The lowest byte stands first.

#### Step 22 of 51, line 63: `cmp eax, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff765921470 <To_Text.To_Text_Next+14>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1c4              452                    r8  0x6671e0           6713824              * rip    0x7ff765921473     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x202              [ IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703d     140700537745469        cs     0x33               51
  rdx 0x31               49                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `cmp` compares `eax`, which holds 452 (in hex `0x1c4`), with the number `0`. Secretly it subtracts: 452 − 0 = 452. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff765921470` and is now `0x7ff765921473`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 51, line 64: `jne .To_Text_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x7ff765921473 <To_Text.To_Text_Next+17>:    jne    0x7ff765921462 <To_Text.To_Text_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1c4              452                    r8  0x6671e0           6713824              * rip    0x7ff765921462     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x202              [ IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703d     140700537745469        cs     0x33               51
  rdx 0x31               49                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.To_Text_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff765921473` and is now `0x7ff765921462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 51, line 58: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff765921462 <To_Text.To_Text_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1c4              452                    r8  0x6671e0           6713824              * rip    0x7ff765921464     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703d     140700537745469        cs     0x33               51
* rdx 0x0                0                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 49 (in hex `0x31`).
- **Registers:**  `rdx` was `0x31` and is now `0x0`. `rip` was `0x7ff765921462` and is now `0x7ff765921464`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 51, line 59: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x7ff765921464 <To_Text.To_Text_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r8  0x6671e0           6713824              * rip    0x7ff765921467     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703d     140700537745469        cs     0x33               51
* rdx 0x2                2                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 452. It is divided by `r11d`, which is 10. Division gives two results: 452 : 10 = 45, remainder 2. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x1c4` and is now `0x2d`. `rdx` was `0x0` and is now `0x2`. `rip` was `0x7ff765921464` and is now `0x7ff765921467`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 51, line 60: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x7ff765921467 <To_Text.To_Text_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x6671e0           6713824              * rip    0x7ff76592146a     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x202              [ IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703d     140700537745469        cs     0x33               51
* rdx 0x32               50                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `edx` held `2`. The processor calculates 2 + 48 = 50 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x2` and is now `0x32`. `rip` was `0x7ff765921467` and is now `0x7ff76592146a`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 51, line 61: `dec r10`

*go one place back*

```text
(gdb) x/i $rip
=> 0x7ff76592146a <To_Text.To_Text_Next+8>:    dec    r10
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x6671e0           6713824              * rip    0x7ff76592146d     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                * r10 0x7ff76592703c     140700537745468        cs     0x33               51
  rdx 0x32               50                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `r10` held `0x7ff76592703d`. `dec` subtracts 1, and now it holds `0x7ff76592703c`.
- **Registers:**  `r10` was `0x7ff76592703d` and is now `0x7ff76592703c`. `rip` was `0x7ff76592146a` and is now `0x7ff76592146d`. The instruction is 3 bytes long (`49 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 51, line 62: `mov [r10], dl`

*store the letter*

```text
(gdb) x/i $rip
=> 0x7ff76592146d <To_Text.To_Text_Next+11>:    mov    BYTE PTR [r10],dl
(gdb) x/1xb 0x7ff76592703c
0x7ff76592703c <Digits+12>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x6671e0           6713824              * rip    0x7ff765921470     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703c     140700537745468        cs     0x33               51
  rdx 0x32               50                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/1xb 0x7ff76592703c
0x7ff76592703c <Digits+12>:    0x32
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff76592703c`. That is the address: `0x7ff76592703c`. It copies 1 byte from `dl` into the memory at `[r10]`. The number is 50 (in hex `0x32`). Before, the memory at `[r10]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff76592146d` and is now `0x7ff765921470`. The instruction is 3 bytes long (`41 88 12`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff76592703c` were `00` and are now `32`. The lowest byte stands first.

#### Step 29 of 51, line 63: `cmp eax, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff765921470 <To_Text.To_Text_Next+14>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x6671e0           6713824              * rip    0x7ff765921473     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703c     140700537745468        cs     0x33               51
  rdx 0x32               50                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `cmp` compares `eax`, which holds 45 (in hex `0x2d`), with the number `0`. Secretly it subtracts: 45 − 0 = 45. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff765921470` and is now `0x7ff765921473`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 51, line 64: `jne .To_Text_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x7ff765921473 <To_Text.To_Text_Next+17>:    jne    0x7ff765921462 <To_Text.To_Text_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x6671e0           6713824              * rip    0x7ff765921462     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703c     140700537745468        cs     0x33               51
  rdx 0x32               50                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.To_Text_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff765921473` and is now `0x7ff765921462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 51, line 58: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff765921462 <To_Text.To_Text_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x6671e0           6713824              * rip    0x7ff765921464     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703c     140700537745468        cs     0x33               51
* rdx 0x0                0                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 50 (in hex `0x32`).
- **Registers:**  `rdx` was `0x32` and is now `0x0`. `rip` was `0x7ff765921462` and is now `0x7ff765921464`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 51, line 59: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x7ff765921464 <To_Text.To_Text_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r8  0x6671e0           6713824              * rip    0x7ff765921467     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703c     140700537745468        cs     0x33               51
* rdx 0x5                5                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 45. It is divided by `r11d`, which is 10. Division gives two results: 45 : 10 = 4, remainder 5. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x2d` and is now `0x4`. `rdx` was `0x0` and is now `0x5`. `rip` was `0x7ff765921464` and is now `0x7ff765921467`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 51, line 60: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x7ff765921467 <To_Text.To_Text_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6671e0           6713824              * rip    0x7ff76592146a     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703c     140700537745468        cs     0x33               51
* rdx 0x35               53                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `edx` held `5`. The processor calculates 5 + 48 = 53 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x5` and is now `0x35`. `rip` was `0x7ff765921467` and is now `0x7ff76592146a`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 51, line 61: `dec r10`

*go one place back*

```text
(gdb) x/i $rip
=> 0x7ff76592146a <To_Text.To_Text_Next+8>:    dec    r10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6671e0           6713824              * rip    0x7ff76592146d     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x202              [ IF ]
  rcx 0xb09a             45210                * r10 0x7ff76592703b     140700537745467        cs     0x33               51
  rdx 0x35               53                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `r10` held `0x7ff76592703c`. `dec` subtracts 1, and now it holds `0x7ff76592703b`.
- **Registers:**  `r10` was `0x7ff76592703c` and is now `0x7ff76592703b`. `rip` was `0x7ff76592146a` and is now `0x7ff76592146d`. The instruction is 3 bytes long (`49 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 51, line 62: `mov [r10], dl`

*store the letter*

```text
(gdb) x/i $rip
=> 0x7ff76592146d <To_Text.To_Text_Next+11>:    mov    BYTE PTR [r10],dl
(gdb) x/1xb 0x7ff76592703b
0x7ff76592703b <Digits+11>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6671e0           6713824              * rip    0x7ff765921470     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x202              [ IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703b     140700537745467        cs     0x33               51
  rdx 0x35               53                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/1xb 0x7ff76592703b
0x7ff76592703b <Digits+11>:    0x35
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff76592703b`. That is the address: `0x7ff76592703b`. It copies 1 byte from `dl` into the memory at `[r10]`. The number is 53 (in hex `0x35`). Before, the memory at `[r10]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff76592146d` and is now `0x7ff765921470`. The instruction is 3 bytes long (`41 88 12`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff76592703b` were `00` and are now `35`. The lowest byte stands first.

#### Step 36 of 51, line 63: `cmp eax, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff765921470 <To_Text.To_Text_Next+14>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6671e0           6713824              * rip    0x7ff765921473     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x202              [ IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703b     140700537745467        cs     0x33               51
  rdx 0x35               53                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `cmp` compares `eax`, which holds `4`, with the number `0`. Secretly it subtracts: 4 − 0 = 4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff765921470` and is now `0x7ff765921473`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 51, line 64: `jne .To_Text_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x7ff765921473 <To_Text.To_Text_Next+17>:    jne    0x7ff765921462 <To_Text.To_Text_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6671e0           6713824              * rip    0x7ff765921462     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x202              [ IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703b     140700537745467        cs     0x33               51
  rdx 0x35               53                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.To_Text_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff765921473` and is now `0x7ff765921462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 51, line 58: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff765921462 <To_Text.To_Text_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x6671e0           6713824              * rip    0x7ff765921464     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703b     140700537745467        cs     0x33               51
* rdx 0x0                0                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 53 (in hex `0x35`).
- **Registers:**  `rdx` was `0x35` and is now `0x0`. `rip` was `0x7ff765921462` and is now `0x7ff765921464`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 51, line 59: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x7ff765921464 <To_Text.To_Text_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x6671e0           6713824              * rip    0x7ff765921467     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703b     140700537745467        cs     0x33               51
* rdx 0x4                4                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 4. It is divided by `r11d`, which is 10. Division gives two results: 4 : 10 = 0, remainder 4. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x4` and is now `0x0`. `rdx` was `0x0` and is now `0x4`. `rip` was `0x7ff765921464` and is now `0x7ff765921467`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 51, line 60: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x7ff765921467 <To_Text.To_Text_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6671e0           6713824              * rip    0x7ff76592146a     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x202              [ IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703b     140700537745467        cs     0x33               51
* rdx 0x34               52                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `edx` held `4`. The processor calculates 4 + 48 = 52 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x4` and is now `0x34`. `rip` was `0x7ff765921467` and is now `0x7ff76592146a`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 51, line 61: `dec r10`

*go one place back*

```text
(gdb) x/i $rip
=> 0x7ff76592146a <To_Text.To_Text_Next+8>:    dec    r10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6671e0           6713824              * rip    0x7ff76592146d     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                * r10 0x7ff76592703a     140700537745466        cs     0x33               51
  rdx 0x34               52                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `r10` held `0x7ff76592703b`. `dec` subtracts 1, and now it holds `0x7ff76592703a`.
- **Registers:**  `r10` was `0x7ff76592703b` and is now `0x7ff76592703a`. `rip` was `0x7ff76592146a` and is now `0x7ff76592146d`. The instruction is 3 bytes long (`49 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 51, line 62: `mov [r10], dl`

*store the letter*

```text
(gdb) x/i $rip
=> 0x7ff76592146d <To_Text.To_Text_Next+11>:    mov    BYTE PTR [r10],dl
(gdb) x/1xb 0x7ff76592703a
0x7ff76592703a <Digits+10>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6671e0           6713824              * rip    0x7ff765921470     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x206              [ PF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703a     140700537745466        cs     0x33               51
  rdx 0x34               52                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/1xb 0x7ff76592703a
0x7ff76592703a <Digits+10>:    0x34
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff76592703a`. That is the address: `0x7ff76592703a`. It copies 1 byte from `dl` into the memory at `[r10]`. The number is 52 (in hex `0x34`). Before, the memory at `[r10]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff76592146d` and is now `0x7ff765921470`. The instruction is 3 bytes long (`41 88 12`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff76592703a` were `00` and are now `34`. The lowest byte stands first.

#### Step 43 of 51, line 63: `cmp eax, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff765921470 <To_Text.To_Text_Next+14>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6671e0           6713824              * rip    0x7ff765921473     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744              * eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703a     140700537745466        cs     0x33               51
  rdx 0x34               52                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff765921470` and is now `0x7ff765921473`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 51, line 64: `jne .To_Text_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x7ff765921473 <To_Text.To_Text_Next+17>:    jne    0x7ff765921462 <To_Text.To_Text_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6671e0           6713824              * rip    0x7ff765921475     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703a     140700537745466        cs     0x33               51
  rdx 0x34               52                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff765921473` and is now `0x7ff765921475`. The instruction is 2 bytes long (`75 ed`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 51, line 65: `mov rax, r10`

*the text begins here*

```text
(gdb) x/i $rip
=> 0x7ff765921475 <To_Text.To_Text_Next+19>:    mov    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x7ff76592703a     140700537745466        r8  0x6671e0           6713824              * rip    0x7ff765921478     <To_Text.To_Text_Ne…
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703a     140700537745466        cs     0x33               51
  rdx 0x34               52                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff76592148f    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff765927050    0x0000000000000001
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It copies 8 bytes from `r10` into `rax`. The number is `0x7ff76592703a`. Before, `rax` held `0`. That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x7ff76592703a`. `rip` was `0x7ff765921475` and is now `0x7ff765921478`. The instruction is 3 bytes long (`4c 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 51, line 66: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff765921478 <To_Text.To_Text_Next+22>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff76592703a     140700537745466        r8  0x6671e0           6713824              * rip    0x7ff76592148f     <main+22>
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x246              [ PF ZF IF ]
  rcx 0xb09a             45210                  r10 0x7ff76592703a     140700537745466        cs     0x33               51
  rdx 0x34               52                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff765927050
0x5ffe80:    0x0000000000000001    0x00007ff7659210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff76592148f`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff765921478` and is now `0x7ff76592148f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `8f 14 92 65 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 47 of 51, line 82: `mov rcx, rax`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff76592148f <main+22>:    mov    rcx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff76592703a     140700537745466        r8  0x6671e0           6713824              * rip    0x7ff765921492     <main+25>
  rbx 0x7ff765927050     140700537745488        r9  0x6636f8           6698744                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff76592703a     140700537745466        r10 0x7ff76592703a     140700537745466        cs     0x33               51
  rdx 0x34               52                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff765927050
0x5ffe80:    0x0000000000000001    0x00007ff7659210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It copies 8 bytes from `rax` into `rcx`. The number is `0x7ff76592703a`. Before, `rcx` held 45210 (in hex `0xb09a`). That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0xb09a` and is now `0x7ff76592703a`. `rip` was `0x7ff76592148f` and is now `0x7ff765921492`. The instruction is 3 bytes long (`48 89 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 51, line 83: `call puts`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff765921492 <main+25>:    call   0x7ff765922710 <puts>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff765921497     <main.main_Pop_Regi…
  rbx 0x7ff765927050     140700537745488      * r9  0x7ffd15f9e3ea     140724972151786      * eflags 0x206              [ PF IF ]
* rcx 0x5ffe00           6290944              * r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x10000            65536                * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff76592703a    0x00007ffd15fe8c98
0x5ffe70:    0x0000000000000005    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff7659210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It calls a function that we did not write: `puts`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff76592703a` and is now `0x0`. `rcx` was `0x7ff76592703a` and is now `0x5ffe00`. `rdx` was `0x34` and is now `0x10000`. `r8` was `0x6671e0` and is now `0x7ffffffffffffffc`. `r9` was `0x6636f8` and is now `0x7ffd15f9e3ea`. `r10` was `0x7ff76592703a` and is now `0x7ffd15eb0000`. `r11` was `0xa` and is now `0x1`. `rip` was `0x7ff765921492` and is now `0x7ff765921497`. The instruction is 5 bytes long (`e8 79 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 51, line 85: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff765921497 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff765921499     <main.main_Pop_Regi…
  rbx 0x7ff765927050     140700537745488        r9  0x7ffd15f9e3ea     140724972151786      * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffe00           6290944                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff76592703a    0x00007ffd15fe8c98
0x5ffe70:    0x0000000000000005    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff7659210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff765921497` and is now `0x7ff765921499`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 51, line 86: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff765921499 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff76592149d     <main.main_Pop_Regi…
  rbx 0x7ff765927050     140700537745488        r9  0x7ffd15f9e3ea     140724972151786      * eflags 0x206              [ PF IF ]
  rcx 0x5ffe00           6290944                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7659210c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7659214a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff765921499` and is now `0x7ff76592149d`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 51, line 87: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff76592149d <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7659210c9     <__tmainCRTStartup+…
  rbx 0x7ff765927050     140700537745488        r9  0x7ffd15f9e3ea     140724972151786        eflags 0x206              [ PF IF ]
  rcx 0x5ffe00           6290944                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x65def0           6676208                es     0x2b               43
  rbp 0x7ff765927058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x65de70           6676080                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7659214a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff765923000
0x7ff765923000 <__data_start__>:    0x9a    0xb0    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7659210c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff76592149d` and is now `0x7ff7659210c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 92 65 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `codes.asm`: the source code

```nasm
;
; FILE: codes.asm
;
; DESCRIPTION:
; Shows the number of every letter of a text.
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
Phrase:
  db        "Hi, Ada!", 0                                       ; text to look at
Text:
  db        "%c  %3d  %02X", 10, 0                              ; line for one letter

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through a text byte by byte.
;
; @details rbx is the address of the letter.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Phrase]                                       ; load address of the text
.main_Next:
  movzx     edx, byte [rbx]                                     ; load one letter
  cmp       edx, 0                                              ; is this the end?
  je        .main_Pop_Registers                                 ; yes, stop
  mov       r8d, edx                                            ; the same as a decimal number
  mov       r9d, edx                                            ; and as a hex number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       rbx                                                 ; go to the next letter
  jmp       .main_Next                                          ; repeat
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                  | **What it does**                                             |
| -------- | ------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`             | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Phrase:`                 | A name for the memory that follows. In the code, `Phrase` is the address of its first byte, and `[Phrase]` is what lies there. |
| 24       | `db "Hi, Ada!", 0`        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 25       | `Text:`                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "%c %3d %02X", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `main:`                   | The function `main` begins here. What it does: Walks through a text byte by byte. |
| 43       | `.main_Push_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 44       | `push rbx`                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 45       | `sub rsp, 32`             | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 46       | `lea rbx, [Phrase]`       | It works out the address of `Phrase` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 47       | `.main_Next:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 48       | `movzx edx, byte [rbx]`   | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 49       | `cmp edx, 0`              | It compares the number in `edx` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 50       | `je .main_Pop_Registers`  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 51       | `mov r8d, edx`            | It copies the number in `edx` into `r8d`. `edx` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 52       | `mov r9d, edx`            | It copies the number in `edx` into `r9d`. `edx` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 53       | `lea rcx, [Text]`         | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `call printf`             | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 55       | `inc rbx`                 | It adds 1 to `rbx` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 56       | `jmp .main_Next`          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 57       | `.main_Pop_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 58       | `xor eax, eax`            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 59       | `add rsp, 32`             | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 60       | `pop rbx`                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 61       | `ret`                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `codes` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK048
PS> nasm -f win64 codes.asm
PS> gcc codes.obj -o codes.exe
PS> gdb -q .\codes.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7d36f1450 in main ()
(gdb) x/i $rip
=> 0x7ff7d36f1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 48 codes
```

#### Step 1 of 82, line 44: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d36f7170     140702380945776        r8  0x6871a0           6844832              * rip    0x7ff7d36f1451     <main+1>
  rbx 0x7ff7d36f7040     140702380945472        r9  0x683698           6829720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67156306f86     200597893574534        cs     0x33               51
  rdx 0x67ded0           6807248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d36f1490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7d36f7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7d36f1450` and is now `0x7ff7d36f1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 6f d3 f7 7f 00 00`. As a number that is `0x7ff7d36f7040`.

#### Step 2 of 82, line 45: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d36f7170     140702380945776        r8  0x6871a0           6844832              * rip    0x7ff7d36f1455     <main+5>
  rbx 0x7ff7d36f7040     140702380945472        r9  0x683698           6829720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67156306f86     200597893574534        cs     0x33               51
  rdx 0x67ded0           6807248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d36f7040
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff7d36f1451` and is now `0x7ff7d36f1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 82, line 46: `lea rbx, [Phrase]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1455 <main+5>:    lea    rbx,[rip+0x1ba4]        # 0x7ff7d36f3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d36f7170     140702380945776        r8  0x6871a0           6844832              * rip    0x7ff7d36f145c     <main.main_Next>
* rbx 0x7ff7d36f3000     140702380929024        r9  0x683698           6829720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67156306f86     200597893574534        cs     0x33               51
  rdx 0x67ded0           6807248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d36f7040
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d36f3000` goes into `rbx`. This is the address of `Phrase`.
- **Registers:**  `rbx` was `0x7ff7d36f7040` and is now `0x7ff7d36f3000`. `rip` was `0x7ff7d36f1455` and is now `0x7ff7d36f145c`. The instruction is 7 bytes long (`48 8d 1d a4 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 82, line 48: `movzx edx, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145c <main.main_Next>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d36f7170     140702380945776        r8  0x6871a0           6844832              * rip    0x7ff7d36f145f     <main.main_Next+3>
  rbx 0x7ff7d36f3000     140702380929024        r9  0x683698           6829720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67156306f86     200597893574534        cs     0x33               51
* rdx 0x48               72                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d36f7040
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d36f3000`. That is the address: `0x7ff7d36f3000`. That is the place that we call `Phrase`. It takes the small number 72 (in hex `0x48`) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 72 (in hex `0x48`).
- **Registers:**  `rdx` was `0x67ded0` and is now `0x48`. `rip` was `0x7ff7d36f145c` and is now `0x7ff7d36f145f`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d36f3000` (`Phrase`): `48`. The lowest byte stands first. Reading does not change them.

#### Step 5 of 82, line 49: `cmp edx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145f <main.main_Next+3>:    cmp    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d36f7170     140702380945776        r8  0x6871a0           6844832              * rip    0x7ff7d36f1462     <main.main_Next+6>
  rbx 0x7ff7d36f3000     140702380929024        r9  0x683698           6829720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67156306f86     200597893574534        cs     0x33               51
  rdx 0x48               72                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d36f7040
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `edx`, which holds 72 (in hex `0x48`), with the number `0`. Secretly it subtracts: 72 − 0 = 72. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d36f145f` and is now `0x7ff7d36f1462`. The instruction is 3 bytes long (`83 fa 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 82, line 50: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1462 <main.main_Next+6>:    je     0x7ff7d36f147b <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d36f7170     140702380945776        r8  0x6871a0           6844832              * rip    0x7ff7d36f1464     <main.main_Next+8>
  rbx 0x7ff7d36f3000     140702380929024        r9  0x683698           6829720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67156306f86     200597893574534        cs     0x33               51
  rdx 0x48               72                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d36f7040
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d36f1462` and is now `0x7ff7d36f1464`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 82, line 51: `mov r8d, edx`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1464 <main.main_Next+8>:    mov    r8d,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d36f7170     140702380945776      * r8  0x48               72                   * rip    0x7ff7d36f1467     <main.main_Next+11>
  rbx 0x7ff7d36f3000     140702380929024        r9  0x683698           6829720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67156306f86     200597893574534        cs     0x33               51
  rdx 0x48               72                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d36f7040
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r8d`. The number is 72 (in hex `0x48`). Before, `r8d` held `0x6871a0`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x6871a0` and is now `0x48`. `rip` was `0x7ff7d36f1464` and is now `0x7ff7d36f1467`. The instruction is 3 bytes long (`41 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 82, line 52: `mov r9d, edx`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1467 <main.main_Next+11>:    mov    r9d,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d36f7170     140702380945776        r8  0x48               72                   * rip    0x7ff7d36f146a     <main.main_Next+14>
  rbx 0x7ff7d36f3000     140702380929024      * r9  0x48               72                     eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67156306f86     200597893574534        cs     0x33               51
  rdx 0x48               72                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d36f7040
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r9d`. The number is 72 (in hex `0x48`). Before, `r9d` held `0x683698`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x683698` and is now `0x48`. `rip` was `0x7ff7d36f1467` and is now `0x7ff7d36f146a`. The instruction is 3 bytes long (`41 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 82, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d36f146a <main.main_Next+14>:    lea    rcx,[rip+0x1b98]        # 0x7ff7d36f3009 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d36f7170     140702380945776        r8  0x48               72                   * rip    0x7ff7d36f1471     <main.main_Next+21>
  rbx 0x7ff7d36f3000     140702380929024        r9  0x48               72                     eflags 0x206              [ PF IF ]
* rcx 0x7ff7d36f3009     140702380929033        r10 0xb67156306f86     200597893574534        cs     0x33               51
  rdx 0x48               72                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d36f7040
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d36f3009` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7d36f3009`. `rip` was `0x7ff7d36f146a` and is now `0x7ff7d36f1471`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 82, line 54: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1471 <main.main_Next+21>:    call   0x7ff7d36f25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1476     <main.main_Next+26>
  rbx 0x7ff7d36f3000     140702380929024      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000048
0x5ffe70:    0x0000000000000048    0x0000000000000048
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7d36f7170` and is now `0xb`. `rcx` was `0x7ff7d36f3009` and is now `0x5ffdb0`. `rdx` was `0x48` and is now `0x10000`. `r8` was `0x48` and is now `0x7ffffffffffffffc`. `r9` was `0x48` and is now `0x2042`. `r10` was `0xb67156306f86` and is now `0x5ffa7e`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7d36f1471` and is now `0x7ff7d36f1476`. The instruction is 5 bytes long (`e8 6a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 82, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1476 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1479     <main.main_Next+29>
* rbx 0x7ff7d36f3001     140702380929025        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000048
0x5ffe70:    0x0000000000000048    0x0000000000000048
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7d36f3000`. `inc` adds 1, and now it holds `0x7ff7d36f3001`.
- **Registers:**  `rbx` was `0x7ff7d36f3000` and is now `0x7ff7d36f3001`. `rip` was `0x7ff7d36f1476` and is now `0x7ff7d36f1479`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 82, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1479 <main.main_Next+29>:    jmp    0x7ff7d36f145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145c     <main.main_Next>
  rbx 0x7ff7d36f3001     140702380929025        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000048
0x5ffe70:    0x0000000000000048    0x0000000000000048
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7d36f1479` and is now `0x7ff7d36f145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 82, line 48: `movzx edx, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145c <main.main_Next>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7d36f3001
0x7ff7d36f3001 <__data_start__+1>:    0x69
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145f     <main.main_Next+3>
  rbx 0x7ff7d36f3001     140702380929025        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x69               105                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000048
0x5ffe70:    0x0000000000000048    0x0000000000000048
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d36f3001
0x7ff7d36f3001 <__data_start__+1>:    0x69
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d36f3001`. That is the address: `0x7ff7d36f3001`. That is the place that we call `Phrase+1`. It takes the small number 105 (in hex `0x69`) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 105 (in hex `0x69`).
- **Registers:**  `rdx` was `0x10000` and is now `0x69`. `rip` was `0x7ff7d36f145c` and is now `0x7ff7d36f145f`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d36f3001` (`Phrase+1`): `69`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 82, line 49: `cmp edx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145f <main.main_Next+3>:    cmp    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1462     <main.main_Next+6>
  rbx 0x7ff7d36f3001     140702380929025        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x69               105                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000048
0x5ffe70:    0x0000000000000048    0x0000000000000048
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `edx`, which holds 105 (in hex `0x69`), with the number `0`. Secretly it subtracts: 105 − 0 = 105. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d36f145f` and is now `0x7ff7d36f1462`. The instruction is 3 bytes long (`83 fa 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 82, line 50: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1462 <main.main_Next+6>:    je     0x7ff7d36f147b <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1464     <main.main_Next+8>
  rbx 0x7ff7d36f3001     140702380929025        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x69               105                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000048
0x5ffe70:    0x0000000000000048    0x0000000000000048
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d36f1462` and is now `0x7ff7d36f1464`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 82, line 51: `mov r8d, edx`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1464 <main.main_Next+8>:    mov    r8d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                   * r8  0x69               105                  * rip    0x7ff7d36f1467     <main.main_Next+11>
  rbx 0x7ff7d36f3001     140702380929025        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x69               105                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000048
0x5ffe70:    0x0000000000000048    0x0000000000000048
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r8d`. The number is 105 (in hex `0x69`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x69`. `rip` was `0x7ff7d36f1464` and is now `0x7ff7d36f1467`. The instruction is 3 bytes long (`41 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 82, line 52: `mov r9d, edx`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1467 <main.main_Next+11>:    mov    r9d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x69               105                  * rip    0x7ff7d36f146a     <main.main_Next+14>
  rbx 0x7ff7d36f3001     140702380929025      * r9  0x69               105                    eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x69               105                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000048
0x5ffe70:    0x0000000000000048    0x0000000000000048
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r9d`. The number is 105 (in hex `0x69`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x69`. `rip` was `0x7ff7d36f1467` and is now `0x7ff7d36f146a`. The instruction is 3 bytes long (`41 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 82, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d36f146a <main.main_Next+14>:    lea    rcx,[rip+0x1b98]        # 0x7ff7d36f3009 <Text>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x69               105                  * rip    0x7ff7d36f1471     <main.main_Next+21>
  rbx 0x7ff7d36f3001     140702380929025        r9  0x69               105                    eflags 0x206              [ PF IF ]
* rcx 0x7ff7d36f3009     140702380929033        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x69               105                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000048
0x5ffe70:    0x0000000000000048    0x0000000000000048
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d36f3009` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d36f3009`. `rip` was `0x7ff7d36f146a` and is now `0x7ff7d36f1471`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 82, line 54: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1471 <main.main_Next+21>:    call   0x7ff7d36f25e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xb                11                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1476     <main.main_Next+26>
  rbx 0x7ff7d36f3001     140702380929025      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000069
0x5ffe70:    0x0000000000000069    0x0000000000000069
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7d36f3009` and is now `0x5ffdb0`. `rdx` was `0x69` and is now `0x10000`. `r8` was `0x69` and is now `0x7ffffffffffffffc`. `r9` was `0x69` and is now `0x2042`. `rip` was `0x7ff7d36f1471` and is now `0x7ff7d36f1476`. The instruction is 5 bytes long (`e8 6a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 82, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1476 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1479     <main.main_Next+29>
* rbx 0x7ff7d36f3002     140702380929026        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000069
0x5ffe70:    0x0000000000000069    0x0000000000000069
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7d36f3001`. `inc` adds 1, and now it holds `0x7ff7d36f3002`.
- **Registers:**  `rbx` was `0x7ff7d36f3001` and is now `0x7ff7d36f3002`. `rip` was `0x7ff7d36f1476` and is now `0x7ff7d36f1479`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 82, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1479 <main.main_Next+29>:    jmp    0x7ff7d36f145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145c     <main.main_Next>
  rbx 0x7ff7d36f3002     140702380929026        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000069
0x5ffe70:    0x0000000000000069    0x0000000000000069
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7d36f1479` and is now `0x7ff7d36f145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 82, line 48: `movzx edx, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145c <main.main_Next>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7d36f3002
0x7ff7d36f3002 <__data_start__+2>:    0x2c
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145f     <main.main_Next+3>
  rbx 0x7ff7d36f3002     140702380929026        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x2c               44                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000069
0x5ffe70:    0x0000000000000069    0x0000000000000069
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d36f3002
0x7ff7d36f3002 <__data_start__+2>:    0x2c
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d36f3002`. That is the address: `0x7ff7d36f3002`. That is the place that we call `Phrase+2`. It takes the small number 44 (in hex `0x2c`) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 44 (in hex `0x2c`).
- **Registers:**  `rdx` was `0x10000` and is now `0x2c`. `rip` was `0x7ff7d36f145c` and is now `0x7ff7d36f145f`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d36f3002` (`Phrase+2`): `2c`. The lowest byte stands first. Reading does not change them.

#### Step 23 of 82, line 49: `cmp edx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145f <main.main_Next+3>:    cmp    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1462     <main.main_Next+6>
  rbx 0x7ff7d36f3002     140702380929026        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x2c               44                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000069
0x5ffe70:    0x0000000000000069    0x0000000000000069
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `edx`, which holds 44 (in hex `0x2c`), with the number `0`. Secretly it subtracts: 44 − 0 = 44. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d36f145f` and is now `0x7ff7d36f1462`. The instruction is 3 bytes long (`83 fa 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 82, line 50: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1462 <main.main_Next+6>:    je     0x7ff7d36f147b <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1464     <main.main_Next+8>
  rbx 0x7ff7d36f3002     140702380929026        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x2c               44                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000069
0x5ffe70:    0x0000000000000069    0x0000000000000069
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d36f1462` and is now `0x7ff7d36f1464`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 82, line 51: `mov r8d, edx`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1464 <main.main_Next+8>:    mov    r8d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                   * r8  0x2c               44                   * rip    0x7ff7d36f1467     <main.main_Next+11>
  rbx 0x7ff7d36f3002     140702380929026        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x2c               44                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000069
0x5ffe70:    0x0000000000000069    0x0000000000000069
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r8d`. The number is 44 (in hex `0x2c`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2c`. `rip` was `0x7ff7d36f1464` and is now `0x7ff7d36f1467`. The instruction is 3 bytes long (`41 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 82, line 52: `mov r9d, edx`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1467 <main.main_Next+11>:    mov    r9d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x2c               44                   * rip    0x7ff7d36f146a     <main.main_Next+14>
  rbx 0x7ff7d36f3002     140702380929026      * r9  0x2c               44                     eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x2c               44                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000069
0x5ffe70:    0x0000000000000069    0x0000000000000069
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r9d`. The number is 44 (in hex `0x2c`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x2c`. `rip` was `0x7ff7d36f1467` and is now `0x7ff7d36f146a`. The instruction is 3 bytes long (`41 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 82, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d36f146a <main.main_Next+14>:    lea    rcx,[rip+0x1b98]        # 0x7ff7d36f3009 <Text>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x2c               44                   * rip    0x7ff7d36f1471     <main.main_Next+21>
  rbx 0x7ff7d36f3002     140702380929026        r9  0x2c               44                     eflags 0x202              [ IF ]
* rcx 0x7ff7d36f3009     140702380929033        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x2c               44                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000069
0x5ffe70:    0x0000000000000069    0x0000000000000069
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d36f3009` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d36f3009`. `rip` was `0x7ff7d36f146a` and is now `0x7ff7d36f1471`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 82, line 54: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1471 <main.main_Next+21>:    call   0x7ff7d36f25e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xb                11                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1476     <main.main_Next+26>
  rbx 0x7ff7d36f3002     140702380929026      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002c
0x5ffe70:    0x000000000000002c    0x000000000000002c
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7d36f3009` and is now `0x5ffdb0`. `rdx` was `0x2c` and is now `0x10000`. `r8` was `0x2c` and is now `0x7ffffffffffffffc`. `r9` was `0x2c` and is now `0x2042`. `rip` was `0x7ff7d36f1471` and is now `0x7ff7d36f1476`. The instruction is 5 bytes long (`e8 6a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 82, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1476 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1479     <main.main_Next+29>
* rbx 0x7ff7d36f3003     140702380929027        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002c
0x5ffe70:    0x000000000000002c    0x000000000000002c
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7d36f3002`. `inc` adds 1, and now it holds `0x7ff7d36f3003`.
- **Registers:**  `rbx` was `0x7ff7d36f3002` and is now `0x7ff7d36f3003`. `rip` was `0x7ff7d36f1476` and is now `0x7ff7d36f1479`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 82, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1479 <main.main_Next+29>:    jmp    0x7ff7d36f145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145c     <main.main_Next>
  rbx 0x7ff7d36f3003     140702380929027        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002c
0x5ffe70:    0x000000000000002c    0x000000000000002c
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7d36f1479` and is now `0x7ff7d36f145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 82, line 48: `movzx edx, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145c <main.main_Next>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7d36f3003
0x7ff7d36f3003 <__data_start__+3>:    0x20
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145f     <main.main_Next+3>
  rbx 0x7ff7d36f3003     140702380929027        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x20               32                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002c
0x5ffe70:    0x000000000000002c    0x000000000000002c
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d36f3003
0x7ff7d36f3003 <__data_start__+3>:    0x20
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d36f3003`. That is the address: `0x7ff7d36f3003`. That is the place that we call `Phrase+3`. It takes the small number 32 (in hex `0x20`) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 32 (in hex `0x20`).
- **Registers:**  `rdx` was `0x10000` and is now `0x20`. `rip` was `0x7ff7d36f145c` and is now `0x7ff7d36f145f`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d36f3003` (`Phrase+3`): `20`. The lowest byte stands first. Reading does not change them.

#### Step 32 of 82, line 49: `cmp edx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145f <main.main_Next+3>:    cmp    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1462     <main.main_Next+6>
  rbx 0x7ff7d36f3003     140702380929027        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x20               32                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002c
0x5ffe70:    0x000000000000002c    0x000000000000002c
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `edx`, which holds 32 (in hex `0x20`), with the number `0`. Secretly it subtracts: 32 − 0 = 32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d36f145f` and is now `0x7ff7d36f1462`. The instruction is 3 bytes long (`83 fa 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 82, line 50: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1462 <main.main_Next+6>:    je     0x7ff7d36f147b <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1464     <main.main_Next+8>
  rbx 0x7ff7d36f3003     140702380929027        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x20               32                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002c
0x5ffe70:    0x000000000000002c    0x000000000000002c
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d36f1462` and is now `0x7ff7d36f1464`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 82, line 51: `mov r8d, edx`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1464 <main.main_Next+8>:    mov    r8d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                   * r8  0x20               32                   * rip    0x7ff7d36f1467     <main.main_Next+11>
  rbx 0x7ff7d36f3003     140702380929027        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x20               32                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002c
0x5ffe70:    0x000000000000002c    0x000000000000002c
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r8d`. The number is 32 (in hex `0x20`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x20`. `rip` was `0x7ff7d36f1464` and is now `0x7ff7d36f1467`. The instruction is 3 bytes long (`41 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 82, line 52: `mov r9d, edx`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1467 <main.main_Next+11>:    mov    r9d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x20               32                   * rip    0x7ff7d36f146a     <main.main_Next+14>
  rbx 0x7ff7d36f3003     140702380929027      * r9  0x20               32                     eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x20               32                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002c
0x5ffe70:    0x000000000000002c    0x000000000000002c
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r9d`. The number is 32 (in hex `0x20`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x20`. `rip` was `0x7ff7d36f1467` and is now `0x7ff7d36f146a`. The instruction is 3 bytes long (`41 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 82, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d36f146a <main.main_Next+14>:    lea    rcx,[rip+0x1b98]        # 0x7ff7d36f3009 <Text>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x20               32                   * rip    0x7ff7d36f1471     <main.main_Next+21>
  rbx 0x7ff7d36f3003     140702380929027        r9  0x20               32                     eflags 0x202              [ IF ]
* rcx 0x7ff7d36f3009     140702380929033        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x20               32                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002c
0x5ffe70:    0x000000000000002c    0x000000000000002c
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d36f3009` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d36f3009`. `rip` was `0x7ff7d36f146a` and is now `0x7ff7d36f1471`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 82, line 54: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1471 <main.main_Next+21>:    call   0x7ff7d36f25e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xb                11                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1476     <main.main_Next+26>
  rbx 0x7ff7d36f3003     140702380929027      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000020
0x5ffe70:    0x0000000000000020    0x0000000000000020
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7d36f3009` and is now `0x5ffdb0`. `rdx` was `0x20` and is now `0x10000`. `r8` was `0x20` and is now `0x7ffffffffffffffc`. `r9` was `0x20` and is now `0x2042`. `rip` was `0x7ff7d36f1471` and is now `0x7ff7d36f1476`. The instruction is 5 bytes long (`e8 6a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 82, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1476 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1479     <main.main_Next+29>
* rbx 0x7ff7d36f3004     140702380929028        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000020
0x5ffe70:    0x0000000000000020    0x0000000000000020
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7d36f3003`. `inc` adds 1, and now it holds `0x7ff7d36f3004`.
- **Registers:**  `rbx` was `0x7ff7d36f3003` and is now `0x7ff7d36f3004`. `rip` was `0x7ff7d36f1476` and is now `0x7ff7d36f1479`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 82, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1479 <main.main_Next+29>:    jmp    0x7ff7d36f145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145c     <main.main_Next>
  rbx 0x7ff7d36f3004     140702380929028        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000020
0x5ffe70:    0x0000000000000020    0x0000000000000020
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7d36f1479` and is now `0x7ff7d36f145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 82, line 48: `movzx edx, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145c <main.main_Next>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7d36f3004
0x7ff7d36f3004 <__data_start__+4>:    0x41
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145f     <main.main_Next+3>
  rbx 0x7ff7d36f3004     140702380929028        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x41               65                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000020
0x5ffe70:    0x0000000000000020    0x0000000000000020
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d36f3004
0x7ff7d36f3004 <__data_start__+4>:    0x41
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d36f3004`. That is the address: `0x7ff7d36f3004`. That is the place that we call `Phrase+4`. It takes the small number 65 (in hex `0x41`) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 65 (in hex `0x41`).
- **Registers:**  `rdx` was `0x10000` and is now `0x41`. `rip` was `0x7ff7d36f145c` and is now `0x7ff7d36f145f`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d36f3004` (`Phrase+4`): `41`. The lowest byte stands first. Reading does not change them.

#### Step 41 of 82, line 49: `cmp edx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145f <main.main_Next+3>:    cmp    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1462     <main.main_Next+6>
  rbx 0x7ff7d36f3004     140702380929028        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x41               65                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000020
0x5ffe70:    0x0000000000000020    0x0000000000000020
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `edx`, which holds 65 (in hex `0x41`), with the number `0`. Secretly it subtracts: 65 − 0 = 65. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d36f145f` and is now `0x7ff7d36f1462`. The instruction is 3 bytes long (`83 fa 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 82, line 50: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1462 <main.main_Next+6>:    je     0x7ff7d36f147b <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1464     <main.main_Next+8>
  rbx 0x7ff7d36f3004     140702380929028        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x41               65                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000020
0x5ffe70:    0x0000000000000020    0x0000000000000020
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d36f1462` and is now `0x7ff7d36f1464`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 82, line 51: `mov r8d, edx`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1464 <main.main_Next+8>:    mov    r8d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                   * r8  0x41               65                   * rip    0x7ff7d36f1467     <main.main_Next+11>
  rbx 0x7ff7d36f3004     140702380929028        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x41               65                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000020
0x5ffe70:    0x0000000000000020    0x0000000000000020
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r8d`. The number is 65 (in hex `0x41`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x41`. `rip` was `0x7ff7d36f1464` and is now `0x7ff7d36f1467`. The instruction is 3 bytes long (`41 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 82, line 52: `mov r9d, edx`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1467 <main.main_Next+11>:    mov    r9d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x41               65                   * rip    0x7ff7d36f146a     <main.main_Next+14>
  rbx 0x7ff7d36f3004     140702380929028      * r9  0x41               65                     eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x41               65                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000020
0x5ffe70:    0x0000000000000020    0x0000000000000020
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r9d`. The number is 65 (in hex `0x41`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x41`. `rip` was `0x7ff7d36f1467` and is now `0x7ff7d36f146a`. The instruction is 3 bytes long (`41 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 82, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d36f146a <main.main_Next+14>:    lea    rcx,[rip+0x1b98]        # 0x7ff7d36f3009 <Text>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x41               65                   * rip    0x7ff7d36f1471     <main.main_Next+21>
  rbx 0x7ff7d36f3004     140702380929028        r9  0x41               65                     eflags 0x206              [ PF IF ]
* rcx 0x7ff7d36f3009     140702380929033        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x41               65                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000020
0x5ffe70:    0x0000000000000020    0x0000000000000020
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d36f3009` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d36f3009`. `rip` was `0x7ff7d36f146a` and is now `0x7ff7d36f1471`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 82, line 54: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1471 <main.main_Next+21>:    call   0x7ff7d36f25e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xb                11                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1476     <main.main_Next+26>
  rbx 0x7ff7d36f3004     140702380929028      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000041    0x0000000000000041
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7d36f3009` and is now `0x5ffdb0`. `rdx` was `0x41` and is now `0x10000`. `r8` was `0x41` and is now `0x7ffffffffffffffc`. `r9` was `0x41` and is now `0x2042`. `rip` was `0x7ff7d36f1471` and is now `0x7ff7d36f1476`. The instruction is 5 bytes long (`e8 6a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 82, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1476 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1479     <main.main_Next+29>
* rbx 0x7ff7d36f3005     140702380929029        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000041    0x0000000000000041
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7d36f3004`. `inc` adds 1, and now it holds `0x7ff7d36f3005`.
- **Registers:**  `rbx` was `0x7ff7d36f3004` and is now `0x7ff7d36f3005`. `rip` was `0x7ff7d36f1476` and is now `0x7ff7d36f1479`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 82, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1479 <main.main_Next+29>:    jmp    0x7ff7d36f145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145c     <main.main_Next>
  rbx 0x7ff7d36f3005     140702380929029        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000041    0x0000000000000041
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7d36f1479` and is now `0x7ff7d36f145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 82, line 48: `movzx edx, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145c <main.main_Next>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7d36f3005
0x7ff7d36f3005 <__data_start__+5>:    0x64
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145f     <main.main_Next+3>
  rbx 0x7ff7d36f3005     140702380929029        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x64               100                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000041    0x0000000000000041
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d36f3005
0x7ff7d36f3005 <__data_start__+5>:    0x64
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d36f3005`. That is the address: `0x7ff7d36f3005`. That is the place that we call `Phrase+5`. It takes the small number 100 (in hex `0x64`) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 100 (in hex `0x64`).
- **Registers:**  `rdx` was `0x10000` and is now `0x64`. `rip` was `0x7ff7d36f145c` and is now `0x7ff7d36f145f`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d36f3005` (`Phrase+5`): `64`. The lowest byte stands first. Reading does not change them.

#### Step 50 of 82, line 49: `cmp edx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145f <main.main_Next+3>:    cmp    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1462     <main.main_Next+6>
  rbx 0x7ff7d36f3005     140702380929029        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x64               100                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000041    0x0000000000000041
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `edx`, which holds 100 (in hex `0x64`), with the number `0`. Secretly it subtracts: 100 − 0 = 100. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d36f145f` and is now `0x7ff7d36f1462`. The instruction is 3 bytes long (`83 fa 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 82, line 50: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1462 <main.main_Next+6>:    je     0x7ff7d36f147b <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1464     <main.main_Next+8>
  rbx 0x7ff7d36f3005     140702380929029        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x64               100                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000041    0x0000000000000041
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d36f1462` and is now `0x7ff7d36f1464`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 82, line 51: `mov r8d, edx`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1464 <main.main_Next+8>:    mov    r8d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                   * r8  0x64               100                  * rip    0x7ff7d36f1467     <main.main_Next+11>
  rbx 0x7ff7d36f3005     140702380929029        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x64               100                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000041    0x0000000000000041
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r8d`. The number is 100 (in hex `0x64`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x64`. `rip` was `0x7ff7d36f1464` and is now `0x7ff7d36f1467`. The instruction is 3 bytes long (`41 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 82, line 52: `mov r9d, edx`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1467 <main.main_Next+11>:    mov    r9d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x64               100                  * rip    0x7ff7d36f146a     <main.main_Next+14>
  rbx 0x7ff7d36f3005     140702380929029      * r9  0x64               100                    eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x64               100                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000041    0x0000000000000041
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r9d`. The number is 100 (in hex `0x64`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x64`. `rip` was `0x7ff7d36f1467` and is now `0x7ff7d36f146a`. The instruction is 3 bytes long (`41 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 82, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d36f146a <main.main_Next+14>:    lea    rcx,[rip+0x1b98]        # 0x7ff7d36f3009 <Text>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x64               100                  * rip    0x7ff7d36f1471     <main.main_Next+21>
  rbx 0x7ff7d36f3005     140702380929029        r9  0x64               100                    eflags 0x202              [ IF ]
* rcx 0x7ff7d36f3009     140702380929033        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x64               100                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000041    0x0000000000000041
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d36f3009` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d36f3009`. `rip` was `0x7ff7d36f146a` and is now `0x7ff7d36f1471`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 82, line 54: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1471 <main.main_Next+21>:    call   0x7ff7d36f25e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xb                11                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1476     <main.main_Next+26>
  rbx 0x7ff7d36f3005     140702380929029      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000064
0x5ffe70:    0x0000000000000064    0x0000000000000064
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7d36f3009` and is now `0x5ffdb0`. `rdx` was `0x64` and is now `0x10000`. `r8` was `0x64` and is now `0x7ffffffffffffffc`. `r9` was `0x64` and is now `0x2042`. `rip` was `0x7ff7d36f1471` and is now `0x7ff7d36f1476`. The instruction is 5 bytes long (`e8 6a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 82, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1476 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1479     <main.main_Next+29>
* rbx 0x7ff7d36f3006     140702380929030        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000064
0x5ffe70:    0x0000000000000064    0x0000000000000064
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7d36f3005`. `inc` adds 1, and now it holds `0x7ff7d36f3006`.
- **Registers:**  `rbx` was `0x7ff7d36f3005` and is now `0x7ff7d36f3006`. `rip` was `0x7ff7d36f1476` and is now `0x7ff7d36f1479`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 82, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1479 <main.main_Next+29>:    jmp    0x7ff7d36f145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145c     <main.main_Next>
  rbx 0x7ff7d36f3006     140702380929030        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000064
0x5ffe70:    0x0000000000000064    0x0000000000000064
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7d36f1479` and is now `0x7ff7d36f145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 82, line 48: `movzx edx, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145c <main.main_Next>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7d36f3006
0x7ff7d36f3006 <__data_start__+6>:    0x61
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145f     <main.main_Next+3>
  rbx 0x7ff7d36f3006     140702380929030        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x61               97                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000064
0x5ffe70:    0x0000000000000064    0x0000000000000064
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d36f3006
0x7ff7d36f3006 <__data_start__+6>:    0x61
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d36f3006`. That is the address: `0x7ff7d36f3006`. That is the place that we call `Phrase+6`. It takes the small number 97 (in hex `0x61`) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 97 (in hex `0x61`).
- **Registers:**  `rdx` was `0x10000` and is now `0x61`. `rip` was `0x7ff7d36f145c` and is now `0x7ff7d36f145f`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d36f3006` (`Phrase+6`): `61`. The lowest byte stands first. Reading does not change them.

#### Step 59 of 82, line 49: `cmp edx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145f <main.main_Next+3>:    cmp    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1462     <main.main_Next+6>
  rbx 0x7ff7d36f3006     140702380929030        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x61               97                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000064
0x5ffe70:    0x0000000000000064    0x0000000000000064
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `edx`, which holds 97 (in hex `0x61`), with the number `0`. Secretly it subtracts: 97 − 0 = 97. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d36f145f` and is now `0x7ff7d36f1462`. The instruction is 3 bytes long (`83 fa 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 82, line 50: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1462 <main.main_Next+6>:    je     0x7ff7d36f147b <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1464     <main.main_Next+8>
  rbx 0x7ff7d36f3006     140702380929030        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x61               97                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000064
0x5ffe70:    0x0000000000000064    0x0000000000000064
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d36f1462` and is now `0x7ff7d36f1464`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 82, line 51: `mov r8d, edx`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1464 <main.main_Next+8>:    mov    r8d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                   * r8  0x61               97                   * rip    0x7ff7d36f1467     <main.main_Next+11>
  rbx 0x7ff7d36f3006     140702380929030        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x61               97                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000064
0x5ffe70:    0x0000000000000064    0x0000000000000064
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r8d`. The number is 97 (in hex `0x61`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x61`. `rip` was `0x7ff7d36f1464` and is now `0x7ff7d36f1467`. The instruction is 3 bytes long (`41 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 82, line 52: `mov r9d, edx`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1467 <main.main_Next+11>:    mov    r9d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x61               97                   * rip    0x7ff7d36f146a     <main.main_Next+14>
  rbx 0x7ff7d36f3006     140702380929030      * r9  0x61               97                     eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x61               97                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000064
0x5ffe70:    0x0000000000000064    0x0000000000000064
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r9d`. The number is 97 (in hex `0x61`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x61`. `rip` was `0x7ff7d36f1467` and is now `0x7ff7d36f146a`. The instruction is 3 bytes long (`41 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 82, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d36f146a <main.main_Next+14>:    lea    rcx,[rip+0x1b98]        # 0x7ff7d36f3009 <Text>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x61               97                   * rip    0x7ff7d36f1471     <main.main_Next+21>
  rbx 0x7ff7d36f3006     140702380929030        r9  0x61               97                     eflags 0x202              [ IF ]
* rcx 0x7ff7d36f3009     140702380929033        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x61               97                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000064
0x5ffe70:    0x0000000000000064    0x0000000000000064
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d36f3009` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d36f3009`. `rip` was `0x7ff7d36f146a` and is now `0x7ff7d36f1471`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 82, line 54: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1471 <main.main_Next+21>:    call   0x7ff7d36f25e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xb                11                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1476     <main.main_Next+26>
  rbx 0x7ff7d36f3006     140702380929030      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000061
0x5ffe70:    0x0000000000000061    0x0000000000000061
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7d36f3009` and is now `0x5ffdb0`. `rdx` was `0x61` and is now `0x10000`. `r8` was `0x61` and is now `0x7ffffffffffffffc`. `r9` was `0x61` and is now `0x2042`. `rip` was `0x7ff7d36f1471` and is now `0x7ff7d36f1476`. The instruction is 5 bytes long (`e8 6a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 65 of 82, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1476 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1479     <main.main_Next+29>
* rbx 0x7ff7d36f3007     140702380929031        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000061
0x5ffe70:    0x0000000000000061    0x0000000000000061
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7d36f3006`. `inc` adds 1, and now it holds `0x7ff7d36f3007`.
- **Registers:**  `rbx` was `0x7ff7d36f3006` and is now `0x7ff7d36f3007`. `rip` was `0x7ff7d36f1476` and is now `0x7ff7d36f1479`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 82, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1479 <main.main_Next+29>:    jmp    0x7ff7d36f145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145c     <main.main_Next>
  rbx 0x7ff7d36f3007     140702380929031        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000061
0x5ffe70:    0x0000000000000061    0x0000000000000061
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7d36f1479` and is now `0x7ff7d36f145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 82, line 48: `movzx edx, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145c <main.main_Next>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7d36f3007
0x7ff7d36f3007 <__data_start__+7>:    0x21
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145f     <main.main_Next+3>
  rbx 0x7ff7d36f3007     140702380929031        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x21               33                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000061
0x5ffe70:    0x0000000000000061    0x0000000000000061
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d36f3007
0x7ff7d36f3007 <__data_start__+7>:    0x21
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d36f3007`. That is the address: `0x7ff7d36f3007`. That is the place that we call `Phrase+7`. It takes the small number 33 (in hex `0x21`) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 33 (in hex `0x21`).
- **Registers:**  `rdx` was `0x10000` and is now `0x21`. `rip` was `0x7ff7d36f145c` and is now `0x7ff7d36f145f`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d36f3007` (`Phrase+7`): `21`. The lowest byte stands first. Reading does not change them.

#### Step 68 of 82, line 49: `cmp edx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145f <main.main_Next+3>:    cmp    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1462     <main.main_Next+6>
  rbx 0x7ff7d36f3007     140702380929031        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x21               33                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000061
0x5ffe70:    0x0000000000000061    0x0000000000000061
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `edx`, which holds 33 (in hex `0x21`), with the number `0`. Secretly it subtracts: 33 − 0 = 33. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d36f145f` and is now `0x7ff7d36f1462`. The instruction is 3 bytes long (`83 fa 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 82, line 50: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1462 <main.main_Next+6>:    je     0x7ff7d36f147b <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1464     <main.main_Next+8>
  rbx 0x7ff7d36f3007     140702380929031        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x21               33                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000061
0x5ffe70:    0x0000000000000061    0x0000000000000061
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d36f1462` and is now `0x7ff7d36f1464`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 82, line 51: `mov r8d, edx`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1464 <main.main_Next+8>:    mov    r8d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                   * r8  0x21               33                   * rip    0x7ff7d36f1467     <main.main_Next+11>
  rbx 0x7ff7d36f3007     140702380929031        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x21               33                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000061
0x5ffe70:    0x0000000000000061    0x0000000000000061
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r8d`. The number is 33 (in hex `0x21`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x21`. `rip` was `0x7ff7d36f1464` and is now `0x7ff7d36f1467`. The instruction is 3 bytes long (`41 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 82, line 52: `mov r9d, edx`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1467 <main.main_Next+11>:    mov    r9d,edx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x21               33                   * rip    0x7ff7d36f146a     <main.main_Next+14>
  rbx 0x7ff7d36f3007     140702380929031      * r9  0x21               33                     eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x21               33                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000061
0x5ffe70:    0x0000000000000061    0x0000000000000061
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r9d`. The number is 33 (in hex `0x21`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x21`. `rip` was `0x7ff7d36f1467` and is now `0x7ff7d36f146a`. The instruction is 3 bytes long (`41 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 82, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d36f146a <main.main_Next+14>:    lea    rcx,[rip+0x1b98]        # 0x7ff7d36f3009 <Text>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x21               33                   * rip    0x7ff7d36f1471     <main.main_Next+21>
  rbx 0x7ff7d36f3007     140702380929031        r9  0x21               33                     eflags 0x206              [ PF IF ]
* rcx 0x7ff7d36f3009     140702380929033        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x21               33                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000061
0x5ffe70:    0x0000000000000061    0x0000000000000061
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d36f3009` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d36f3009`. `rip` was `0x7ff7d36f146a` and is now `0x7ff7d36f1471`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 82, line 54: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1471 <main.main_Next+21>:    call   0x7ff7d36f25e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xb                11                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1476     <main.main_Next+26>
  rbx 0x7ff7d36f3007     140702380929031      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000021
0x5ffe70:    0x0000000000000021    0x0000000000000021
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7d36f3009` and is now `0x5ffdb0`. `rdx` was `0x21` and is now `0x10000`. `r8` was `0x21` and is now `0x7ffffffffffffffc`. `r9` was `0x21` and is now `0x2042`. `rip` was `0x7ff7d36f1471` and is now `0x7ff7d36f1476`. The instruction is 5 bytes long (`e8 6a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 82, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1476 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1479     <main.main_Next+29>
* rbx 0x7ff7d36f3008     140702380929032        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000021
0x5ffe70:    0x0000000000000021    0x0000000000000021
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7d36f3007`. `inc` adds 1, and now it holds `0x7ff7d36f3008`.
- **Registers:**  `rbx` was `0x7ff7d36f3007` and is now `0x7ff7d36f3008`. `rip` was `0x7ff7d36f1476` and is now `0x7ff7d36f1479`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 82, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1479 <main.main_Next+29>:    jmp    0x7ff7d36f145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145c     <main.main_Next>
  rbx 0x7ff7d36f3008     140702380929032        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000021
0x5ffe70:    0x0000000000000021    0x0000000000000021
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7d36f1479` and is now `0x7ff7d36f145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 82, line 48: `movzx edx, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145c <main.main_Next>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7d36f3008
0x7ff7d36f3008 <__data_start__+8>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f145f     <main.main_Next+3>
  rbx 0x7ff7d36f3008     140702380929032        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000021
0x5ffe70:    0x0000000000000021    0x0000000000000021
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d36f3008
0x7ff7d36f3008 <__data_start__+8>:    0x00
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d36f3008`. That is the address: `0x7ff7d36f3008`. That is the place that we call `Phrase+8`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7d36f145c` and is now `0x7ff7d36f145f`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d36f3008` (`Phrase+8`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 77 of 82, line 49: `cmp edx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7d36f145f <main.main_Next+3>:    cmp    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1462     <main.main_Next+6>
  rbx 0x7ff7d36f3008     140702380929032        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000021
0x5ffe70:    0x0000000000000021    0x0000000000000021
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `edx`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d36f145f` and is now `0x7ff7d36f1462`. The instruction is 3 bytes long (`83 fa 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 82, line 50: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1462 <main.main_Next+6>:    je     0x7ff7d36f147b <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f147b     <main.main_Pop_Regi…
  rbx 0x7ff7d36f3008     140702380929032        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000021
0x5ffe70:    0x0000000000000021    0x0000000000000021
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7d36f1462` and is now `0x7ff7d36f147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 82, line 58: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7d36f147b <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f147d     <main.main_Pop_Regi…
  rbx 0x7ff7d36f3008     140702380929032        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000021
0x5ffe70:    0x0000000000000021    0x0000000000000021
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x7ff7d36f147b` and is now `0x7ff7d36f147d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 82, line 59: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d36f147d <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1481     <main.main_Pop_Regi…
  rbx 0x7ff7d36f3008     140702380929032        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d36f7040    0x00007ff7d36f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d36f1490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff7d36f147d` and is now `0x7ff7d36f1481`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 81 of 82, line 60: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1481 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f1482     <main.main_Pop_Regi…
* rbx 0x7ff7d36f7040     140702380945472        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7d36f10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d36f1490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7d36f7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x7ff7d36f3008` and is now `0x7ff7d36f7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7d36f1481` and is now `0x7ff7d36f1482`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 6f d3 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 82 of 82, line 61: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7d36f1482 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d36f10c9     <__tmainCRTStartup+…
  rbx 0x7ff7d36f7040     140702380945472        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x67ded0           6807248                es     0x2b               43
  rbp 0x7ff7d36f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x67de50           6807120                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d36f1490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/24xb 0x7ff7d36f3000
0x7ff7d36f3000 <__data_start__>:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x7ff7d36f3008 <__data_start__+8>:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x7ff7d36f3010 <Text+7>:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d36f10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7d36f1482` and is now `0x7ff7d36f10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 6f d3 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `upper.asm`: the source code

```nasm
;
; FILE: upper.asm
;
; DESCRIPTION:
; Makes all letters of a text large.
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
Phrase:
  db        "Level 7: the server room", 10, 0                   ; text to change

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes all letters of a text large.
;
; @details It changes the text itself. Only a to z are touched.
;
; @param   rcx  address of the text
; @retval  None
;
To_Upper:
.To_Upper_Next:
  movzx     eax, byte [rcx]                                     ; load one letter
  cmp       eax, 0                                              ; is this the end?
  je        .To_Upper_Done                                      ; yes, stop
  cmp       eax, 'a'                                            ; is it before a?
  jb        .To_Upper_Skip                                      ; then leave it alone
  cmp       eax, 'z'                                            ; is it behind z?
  ja        .To_Upper_Skip                                      ; then leave it alone
  and       byte [rcx], ~32                                     ; clear bit 5
.To_Upper_Skip:
  inc       rcx                                                 ; go to the next letter
  jmp       .To_Upper_Next                                      ; repeat
.To_Upper_Done:
  ret                                                           ; return to caller

;
; @brief   Changes a text and shows it.
;
; @details The text lies in .data, so it can be changed.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Phrase]                                       ; load address of the text
  call      To_Upper                                            ; change it
  lea       rcx, [Phrase]                                       ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                               | **What it does**                                             |
| -------- | -------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                          | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                        | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                          | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                        | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Phrase:`                              | A name for the memory that follows. In the code, `Phrase` is the address of its first byte, and `[Phrase]` is what lies there. |
| 24       | `db "Level 7: the server room", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                        | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `To_Upper:`                            | The function `To_Upper` begins here. What it does: Makes all letters of a text large. |
| 41       | `.To_Upper_Next:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Upper_Next`. |
| 42       | `movzx eax, byte [rcx]`                | It copies the number in memory at the address in `rcx` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 43       | `cmp eax, 0`                           | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 44       | `je .To_Upper_Done`                    | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.To_Upper_Done`. If no, it simply goes on with the next line. |
| 45       | `cmp eax, 'a'`                         | It compares the number in `eax` (4 bytes) with the letter a (code 97). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 46       | `jb .To_Upper_Skip`                    | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.To_Upper_Skip`. If no, it simply goes on with the next line. |
| 47       | `cmp eax, 'z'`                         | It compares the number in `eax` (4 bytes) with the letter z (code 122). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 48       | `ja .To_Upper_Skip`                    | It asks: was the first number above the second, without a sign? The flags know it: yes means CF is 0 and ZF is 0. If yes, the program goes on at `.To_Upper_Skip`. If no, it simply goes on with the next line. |
| 49       | `and byte [rcx], ~32`                  | It keeps the bits of the memory at the address in `rcx` where the number `~32` also has a 1, and sets all others to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 50       | `.To_Upper_Skip:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Upper_Skip`. |
| 51       | `inc rcx`                              | It adds 1 to `rcx` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 52       | `jmp .To_Upper_Next`                   | It jumps to `.To_Upper_Next`, always, without a question. The program goes on there. No flag changes. |
| 53       | `.To_Upper_Done:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Upper_Done`. |
| 54       | `ret`                                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 64       | `main:`                                | The function `main` begins here. What it does: Changes a text and shows it. |
| 65       | `.main_Push_Registers:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 66       | `sub rsp, 40`                          | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 67       | `lea rcx, [Phrase]`                    | It works out the address of `Phrase` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `call To_Upper`                        | It calls the function `To_Upper`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `To_Upper`. When `To_Upper` is done, its `ret` comes back to the next line. What `To_Upper` does: Makes all letters of a text large. |
| 69       | `lea rcx, [Phrase]`                    | It works out the address of `Phrase` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `call printf`                          | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 71       | `.main_Pop_Registers:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 72       | `xor eax, eax`                         | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 73       | `add rsp, 40`                          | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 74       | `ret`                                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `upper` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK048
PS> nasm -f win64 upper.asm
PS> gcc upper.obj -o upper.exe
PS> gdb -q .\upper.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff71816146b in main ()
(gdb) x/i $rip
=> 0x7ff71816146b <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 48 upper
```

#### Step 1 of 238, line 66: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff71816146b <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff718167170     140699237773680        r8  0x6571a0           6648224              * rip    0x7ff71816146f     <main+4>
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff718167040
0x5ffe80:    0x0000000000000001    0x00007ff7181610c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff71816146b` and is now `0x7ff71816146f`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 238, line 67: `lea rcx, [Phrase]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff71816146f <main+4>:    lea    rcx,[rip+0x1b8a]        # 0x7ff718163000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff718167170     140699237773680        r8  0x6571a0           6648224              * rip    0x7ff718161476     <main+11>
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x206              [ PF IF ]
* rcx 0x7ff718163000     140699237756928        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff718167040
0x5ffe80:    0x0000000000000001    0x00007ff7181610c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff718163000` goes into `rcx`. This is the address of `Phrase`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff718163000`. `rip` was `0x7ff71816146f` and is now `0x7ff718161476`. The instruction is 7 bytes long (`48 8d 0d 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 238, line 68: `call To_Upper`

*change it*

```text
(gdb) x/i $rip
=> 0x7ff718161476 <main+11>:    call   0x7ff718161450 <To_Upper.To_Upper_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff718167170     140699237773680        r8  0x6571a0           6648224              * rip    0x7ff718161450     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x206              [ PF IF ]
  rcx 0x7ff718163000     140699237756928        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71816147b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `To_Upper`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff718161476` and is now `0x7ff718161450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `7b 14 16 18 f7 7f 00 00`. As a number that is `0x7ff71816147b`.

#### Step 4 of 238, line 42: `movzx eax, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff718161450 <To_Upper.To_Upper_Next>:    movzx  eax,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c
(gdb) stepi
(gdb) info registers
* rax 0x4c               76                     r8  0x6571a0           6648224              * rip    0x7ff718161453     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x206              [ PF IF ]
  rcx 0x7ff718163000     140699237756928        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/1xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff718163000`. That is the address: `0x7ff718163000`. That is the place that we call `Phrase`. It takes the small number 76 (in hex `0x4c`) from the memory at `[rcx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 76 (in hex `0x4c`).
- **Registers:**  `rax` was `0x7ff718167170` and is now `0x4c`. `rip` was `0x7ff718161450` and is now `0x7ff718161453`. The instruction is 3 bytes long (`0f b6 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff718163000` (`Phrase`): `4c`. The lowest byte stands first. Reading does not change them.

#### Step 5 of 238, line 43: `cmp eax, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff718161453 <To_Upper.To_Upper_Next+3>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x4c               76                     r8  0x6571a0           6648224              * rip    0x7ff718161456     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x202              [ IF ]
  rcx 0x7ff718163000     140699237756928        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 76 (in hex `0x4c`), with the number `0`. Secretly it subtracts: 76 − 0 = 76. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff718161453` and is now `0x7ff718161456`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 238, line 44: `je .To_Upper_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff718161456 <To_Upper.To_Upper_Next+6>:    je     0x7ff71816146a <To_Upper.To_Upper_Done>
(gdb) stepi
(gdb) info registers
  rax 0x4c               76                     r8  0x6571a0           6648224              * rip    0x7ff718161458     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
  rcx 0x7ff718163000     140699237756928        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff718161456` and is now `0x7ff718161458`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 238, line 45: `cmp eax, 'a'`

*is it before a?*

```text
(gdb) x/i $rip
=> 0x7ff718161458 <To_Upper.To_Upper_Next+8>:    cmp    eax,0x61
(gdb) stepi
(gdb) info registers
  rax 0x4c               76                     r8  0x6571a0           6648224              * rip    0x7ff71816145b     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff718163000     140699237756928        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 76 (in hex `0x4c`), with the number 97 (in hex `0x61`). Secretly it subtracts: 76 − 97 = -21. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff718161458` and is now `0x7ff71816145b`. The instruction is 3 bytes long (`83 f8 61`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 238, line 46: `jb .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x7ff71816145b <To_Upper.To_Upper_Next+11>:    jb     0x7ff718161465 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x4c               76                     r8  0x6571a0           6648224              * rip    0x7ff718161465     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff718163000     140699237756928        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.To_Upper_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff71816145b` and is now `0x7ff718161465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 238, line 51: `inc rcx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff718161465 <To_Upper.To_Upper_Skip>:    inc    rcx
(gdb) stepi
(gdb) info registers
  rax 0x4c               76                     r8  0x6571a0           6648224              * rip    0x7ff718161468     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x203              [ CF IF ]
* rcx 0x7ff718163001     140699237756929        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `rcx` held `0x7ff718163000`. `inc` adds 1, and now it holds `0x7ff718163001`.
- **Registers:**  `rcx` was `0x7ff718163000` and is now `0x7ff718163001`. `rip` was `0x7ff718161465` and is now `0x7ff718161468`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `inc` never touches it. Now: `CF=1` **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 238, line 52: `jmp .To_Upper_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff718161468 <To_Upper.To_Upper_Skip+3>:    jmp    0x7ff718161450 <To_Upper.To_Upper_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4c               76                     r8  0x6571a0           6648224              * rip    0x7ff718161450     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x203              [ CF IF ]
  rcx 0x7ff718163001     140699237756929        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Upper_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff718161468` and is now `0x7ff718161450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 238, line 42: `movzx eax, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff718161450 <To_Upper.To_Upper_Next>:    movzx  eax,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff718163001
0x7ff718163001 <__data_start__+1>:    0x65
(gdb) stepi
(gdb) info registers
* rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161453     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x203              [ CF IF ]
  rcx 0x7ff718163001     140699237756929        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/1xb 0x7ff718163001
0x7ff718163001 <__data_start__+1>:    0x65
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff718163001`. That is the address: `0x7ff718163001`. That is the place that we call `Phrase+1`. It takes the small number 101 (in hex `0x65`) from the memory at `[rcx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 101 (in hex `0x65`).
- **Registers:**  `rax` was `0x4c` and is now `0x65`. `rip` was `0x7ff718161450` and is now `0x7ff718161453`. The instruction is 3 bytes long (`0f b6 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff718163001` (`Phrase+1`): `65`. The lowest byte stands first. Reading does not change them.

#### Step 12 of 238, line 43: `cmp eax, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff718161453 <To_Upper.To_Upper_Next+3>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161456     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x206              [ PF IF ]
  rcx 0x7ff718163001     140699237756929        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with the number `0`. Secretly it subtracts: 101 − 0 = 101. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff718161453` and is now `0x7ff718161456`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 238, line 44: `je .To_Upper_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff718161456 <To_Upper.To_Upper_Next+6>:    je     0x7ff71816146a <To_Upper.To_Upper_Done>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161458     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x206              [ PF IF ]
  rcx 0x7ff718163001     140699237756929        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff718161456` and is now `0x7ff718161458`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 238, line 45: `cmp eax, 'a'`

*is it before a?*

```text
(gdb) x/i $rip
=> 0x7ff718161458 <To_Upper.To_Upper_Next+8>:    cmp    eax,0x61
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff71816145b     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x202              [ IF ]
  rcx 0x7ff718163001     140699237756929        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with the number 97 (in hex `0x61`). Secretly it subtracts: 101 − 97 = 4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff718161458` and is now `0x7ff71816145b`. The instruction is 3 bytes long (`83 f8 61`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 238, line 46: `jb .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x7ff71816145b <To_Upper.To_Upper_Next+11>:    jb     0x7ff718161465 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff71816145d     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
  rcx 0x7ff718163001     140699237756929        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff71816145b` and is now `0x7ff71816145d`. The instruction is 2 bytes long (`72 08`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 238, line 47: `cmp eax, 'z'`

*is it behind z?*

```text
(gdb) x/i $rip
=> 0x7ff71816145d <To_Upper.To_Upper_Next+13>:    cmp    eax,0x7a
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161460     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff718163001     140699237756929        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with the number 122 (in hex `0x7a`). Secretly it subtracts: 101 − 122 = -21. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff71816145d` and is now `0x7ff718161460`. The instruction is 3 bytes long (`83 f8 7a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 238, line 48: `ja .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x7ff718161460 <To_Upper.To_Upper_Next+16>:    ja     0x7ff718161465 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161462     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff718163001     140699237756929        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff718161460` and is now `0x7ff718161462`. The instruction is 2 bytes long (`77 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 238, line 49: `and byte [rcx], ~32`

*clear bit 5*

```text
(gdb) x/i $rip
=> 0x7ff718161462 <To_Upper.To_Upper_Next+18>:    and    BYTE PTR [rcx],0xdf
(gdb) x/1xb 0x7ff718163001
0x7ff718163001 <__data_start__+1>:    0x65
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161465     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x202              [ IF ]
  rcx 0x7ff718163001     140699237756929        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/1xb 0x7ff718163001
0x7ff718163001 <__data_start__+1>:    0x45
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff718163001`. That is the address: `0x7ff718163001`. That is the place that we call `Phrase+1`. It works on each pair of bits. The result bit is 1 only if both bits are 1. `01100101 first11011111 second01000101 result = 69`
- **Registers:**  `rip` was `0x7ff718161462` and is now `0x7ff718161465`. The instruction is 3 bytes long (`80 21 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff718163001` (`Phrase+1`) were `65` and are now `45`. The lowest byte stands first.

#### Step 19 of 238, line 51: `inc rcx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff718161465 <To_Upper.To_Upper_Skip>:    inc    rcx
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161468     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
* rcx 0x7ff718163002     140699237756930        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `rcx` held `0x7ff718163001`. `inc` adds 1, and now it holds `0x7ff718163002`.
- **Registers:**  `rcx` was `0x7ff718163001` and is now `0x7ff718163002`. `rip` was `0x7ff718161465` and is now `0x7ff718161468`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 238, line 52: `jmp .To_Upper_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff718161468 <To_Upper.To_Upper_Skip+3>:    jmp    0x7ff718161450 <To_Upper.To_Upper_Next>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161450     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
  rcx 0x7ff718163002     140699237756930        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Upper_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff718161468` and is now `0x7ff718161450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 238, line 42: `movzx eax, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff718161450 <To_Upper.To_Upper_Next>:    movzx  eax,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff718163002
0x7ff718163002 <__data_start__+2>:    0x76
(gdb) stepi
(gdb) info registers
* rax 0x76               118                    r8  0x6571a0           6648224              * rip    0x7ff718161453     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
  rcx 0x7ff718163002     140699237756930        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/1xb 0x7ff718163002
0x7ff718163002 <__data_start__+2>:    0x76
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff718163002`. That is the address: `0x7ff718163002`. That is the place that we call `Phrase+2`. It takes the small number 118 (in hex `0x76`) from the memory at `[rcx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 118 (in hex `0x76`).
- **Registers:**  `rax` was `0x65` and is now `0x76`. `rip` was `0x7ff718161450` and is now `0x7ff718161453`. The instruction is 3 bytes long (`0f b6 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff718163002` (`Phrase+2`): `76`. The lowest byte stands first. Reading does not change them.

#### Step 22 of 238, line 43: `cmp eax, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff718161453 <To_Upper.To_Upper_Next+3>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r8  0x6571a0           6648224              * rip    0x7ff718161456     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
  rcx 0x7ff718163002     140699237756930        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 118 (in hex `0x76`), with the number `0`. Secretly it subtracts: 118 − 0 = 118. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff718161453` and is now `0x7ff718161456`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 238, line 44: `je .To_Upper_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff718161456 <To_Upper.To_Upper_Next+6>:    je     0x7ff71816146a <To_Upper.To_Upper_Done>
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r8  0x6571a0           6648224              * rip    0x7ff718161458     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
  rcx 0x7ff718163002     140699237756930        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff718161456` and is now `0x7ff718161458`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 238, line 45: `cmp eax, 'a'`

*is it before a?*

```text
(gdb) x/i $rip
=> 0x7ff718161458 <To_Upper.To_Upper_Next+8>:    cmp    eax,0x61
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r8  0x6571a0           6648224              * rip    0x7ff71816145b     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
  rcx 0x7ff718163002     140699237756930        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 118 (in hex `0x76`), with the number 97 (in hex `0x61`). Secretly it subtracts: 118 − 97 = 21. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff718161458` and is now `0x7ff71816145b`. The instruction is 3 bytes long (`83 f8 61`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 238, line 46: `jb .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x7ff71816145b <To_Upper.To_Upper_Next+11>:    jb     0x7ff718161465 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r8  0x6571a0           6648224              * rip    0x7ff71816145d     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
  rcx 0x7ff718163002     140699237756930        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff71816145b` and is now `0x7ff71816145d`. The instruction is 2 bytes long (`72 08`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 238, line 47: `cmp eax, 'z'`

*is it behind z?*

```text
(gdb) x/i $rip
=> 0x7ff71816145d <To_Upper.To_Upper_Next+13>:    cmp    eax,0x7a
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r8  0x6571a0           6648224              * rip    0x7ff718161460     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff718163002     140699237756930        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 118 (in hex `0x76`), with the number 122 (in hex `0x7a`). Secretly it subtracts: 118 − 122 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff71816145d` and is now `0x7ff718161460`. The instruction is 3 bytes long (`83 f8 7a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 238, line 48: `ja .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x7ff718161460 <To_Upper.To_Upper_Next+16>:    ja     0x7ff718161465 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r8  0x6571a0           6648224              * rip    0x7ff718161462     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff718163002     140699237756930        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff718161460` and is now `0x7ff718161462`. The instruction is 2 bytes long (`77 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 238, line 49: `and byte [rcx], ~32`

*clear bit 5*

```text
(gdb) x/i $rip
=> 0x7ff718161462 <To_Upper.To_Upper_Next+18>:    and    BYTE PTR [rcx],0xdf
(gdb) x/1xb 0x7ff718163002
0x7ff718163002 <__data_start__+2>:    0x76
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r8  0x6571a0           6648224              * rip    0x7ff718161465     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x206              [ PF IF ]
  rcx 0x7ff718163002     140699237756930        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/1xb 0x7ff718163002
0x7ff718163002 <__data_start__+2>:    0x56
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff718163002`. That is the address: `0x7ff718163002`. That is the place that we call `Phrase+2`. It works on each pair of bits. The result bit is 1 only if both bits are 1. `01110110 first11011111 second01010110 result = 86`
- **Registers:**  `rip` was `0x7ff718161462` and is now `0x7ff718161465`. The instruction is 3 bytes long (`80 21 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff718163002` (`Phrase+2`) were `76` and are now `56`. The lowest byte stands first.

#### Step 29 of 238, line 51: `inc rcx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff718161465 <To_Upper.To_Upper_Skip>:    inc    rcx
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r8  0x6571a0           6648224              * rip    0x7ff718161468     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x206              [ PF IF ]
* rcx 0x7ff718163003     140699237756931        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `rcx` held `0x7ff718163002`. `inc` adds 1, and now it holds `0x7ff718163003`.
- **Registers:**  `rcx` was `0x7ff718163002` and is now `0x7ff718163003`. `rip` was `0x7ff718161465` and is now `0x7ff718161468`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 238, line 52: `jmp .To_Upper_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff718161468 <To_Upper.To_Upper_Skip+3>:    jmp    0x7ff718161450 <To_Upper.To_Upper_Next>
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r8  0x6571a0           6648224              * rip    0x7ff718161450     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x206              [ PF IF ]
  rcx 0x7ff718163003     140699237756931        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Upper_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff718161468` and is now `0x7ff718161450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 238, line 42: `movzx eax, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff718161450 <To_Upper.To_Upper_Next>:    movzx  eax,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff718163003
0x7ff718163003 <__data_start__+3>:    0x65
(gdb) stepi
(gdb) info registers
* rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161453     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x206              [ PF IF ]
  rcx 0x7ff718163003     140699237756931        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/1xb 0x7ff718163003
0x7ff718163003 <__data_start__+3>:    0x65
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff718163003`. That is the address: `0x7ff718163003`. That is the place that we call `Phrase+3`. It takes the small number 101 (in hex `0x65`) from the memory at `[rcx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 101 (in hex `0x65`).
- **Registers:**  `rax` was `0x76` and is now `0x65`. `rip` was `0x7ff718161450` and is now `0x7ff718161453`. The instruction is 3 bytes long (`0f b6 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff718163003` (`Phrase+3`): `65`. The lowest byte stands first. Reading does not change them.

#### Step 32 of 238, line 43: `cmp eax, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff718161453 <To_Upper.To_Upper_Next+3>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161456     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x206              [ PF IF ]
  rcx 0x7ff718163003     140699237756931        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with the number `0`. Secretly it subtracts: 101 − 0 = 101. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff718161453` and is now `0x7ff718161456`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 238, line 44: `je .To_Upper_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff718161456 <To_Upper.To_Upper_Next+6>:    je     0x7ff71816146a <To_Upper.To_Upper_Done>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161458     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x206              [ PF IF ]
  rcx 0x7ff718163003     140699237756931        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff718161456` and is now `0x7ff718161458`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 238, line 45: `cmp eax, 'a'`

*is it before a?*

```text
(gdb) x/i $rip
=> 0x7ff718161458 <To_Upper.To_Upper_Next+8>:    cmp    eax,0x61
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff71816145b     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x202              [ IF ]
  rcx 0x7ff718163003     140699237756931        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with the number 97 (in hex `0x61`). Secretly it subtracts: 101 − 97 = 4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff718161458` and is now `0x7ff71816145b`. The instruction is 3 bytes long (`83 f8 61`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 238, line 46: `jb .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x7ff71816145b <To_Upper.To_Upper_Next+11>:    jb     0x7ff718161465 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff71816145d     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
  rcx 0x7ff718163003     140699237756931        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff71816145b` and is now `0x7ff71816145d`. The instruction is 2 bytes long (`72 08`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 238, line 47: `cmp eax, 'z'`

*is it behind z?*

```text
(gdb) x/i $rip
=> 0x7ff71816145d <To_Upper.To_Upper_Next+13>:    cmp    eax,0x7a
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161460     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff718163003     140699237756931        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with the number 122 (in hex `0x7a`). Secretly it subtracts: 101 − 122 = -21. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff71816145d` and is now `0x7ff718161460`. The instruction is 3 bytes long (`83 f8 7a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 238, line 48: `ja .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x7ff718161460 <To_Upper.To_Upper_Next+16>:    ja     0x7ff718161465 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161462     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff718163003     140699237756931        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff718161460` and is now `0x7ff718161462`. The instruction is 2 bytes long (`77 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 238, line 49: `and byte [rcx], ~32`

*clear bit 5*

```text
(gdb) x/i $rip
=> 0x7ff718161462 <To_Upper.To_Upper_Next+18>:    and    BYTE PTR [rcx],0xdf
(gdb) x/1xb 0x7ff718163003
0x7ff718163003 <__data_start__+3>:    0x65
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161465     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x202              [ IF ]
  rcx 0x7ff718163003     140699237756931        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/1xb 0x7ff718163003
0x7ff718163003 <__data_start__+3>:    0x45
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x45    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff718163003`. That is the address: `0x7ff718163003`. That is the place that we call `Phrase+3`. It works on each pair of bits. The result bit is 1 only if both bits are 1. `01100101 first11011111 second01000101 result = 69`
- **Registers:**  `rip` was `0x7ff718161462` and is now `0x7ff718161465`. The instruction is 3 bytes long (`80 21 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff718163003` (`Phrase+3`) were `65` and are now `45`. The lowest byte stands first.

#### Step 39 of 238, line 51: `inc rcx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x7ff718161465 <To_Upper.To_Upper_Skip>:    inc    rcx
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161468     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
* rcx 0x7ff718163004     140699237756932        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x45    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `rcx` held `0x7ff718163003`. `inc` adds 1, and now it holds `0x7ff718163004`.
- **Registers:**  `rcx` was `0x7ff718163003` and is now `0x7ff718163004`. `rip` was `0x7ff718161465` and is now `0x7ff718161468`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 238, line 52: `jmp .To_Upper_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff718161468 <To_Upper.To_Upper_Skip+3>:    jmp    0x7ff718161450 <To_Upper.To_Upper_Next>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x6571a0           6648224              * rip    0x7ff718161450     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
  rcx 0x7ff718163004     140699237756932        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x45    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Upper_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff718161468` and is now `0x7ff718161450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 238, line 42: `movzx eax, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff718161450 <To_Upper.To_Upper_Next>:    movzx  eax,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff718163004
0x7ff718163004 <__data_start__+4>:    0x6c
(gdb) stepi
(gdb) info registers
* rax 0x6c               108                    r8  0x6571a0           6648224              * rip    0x7ff718161453     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
  rcx 0x7ff718163004     140699237756932        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/1xb 0x7ff718163004
0x7ff718163004 <__data_start__+4>:    0x6c
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x45    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff718163004`. That is the address: `0x7ff718163004`. That is the place that we call `Phrase+4`. It takes the small number 108 (in hex `0x6c`) from the memory at `[rcx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 108 (in hex `0x6c`).
- **Registers:**  `rax` was `0x65` and is now `0x6c`. `rip` was `0x7ff718161450` and is now `0x7ff718161453`. The instruction is 3 bytes long (`0f b6 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff718163004` (`Phrase+4`): `6c`. The lowest byte stands first. Reading does not change them.

#### Step 42 of 238, line 43: `cmp eax, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff718161453 <To_Upper.To_Upper_Next+3>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x6c               108                    r8  0x6571a0           6648224              * rip    0x7ff718161456     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x206              [ PF IF ]
  rcx 0x7ff718163004     140699237756932        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x45    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 108 (in hex `0x6c`), with the number `0`. Secretly it subtracts: 108 − 0 = 108. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff718161453` and is now `0x7ff718161456`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 238, line 44: `je .To_Upper_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff718161456 <To_Upper.To_Upper_Next+6>:    je     0x7ff71816146a <To_Upper.To_Upper_Done>
(gdb) stepi
(gdb) info registers
  rax 0x6c               108                    r8  0x6571a0           6648224              * rip    0x7ff718161458     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x206              [ PF IF ]
  rcx 0x7ff718163004     140699237756932        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x45    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff718161456` and is now `0x7ff718161458`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 238, line 45: `cmp eax, 'a'`

*is it before a?*

```text
(gdb) x/i $rip
=> 0x7ff718161458 <To_Upper.To_Upper_Next+8>:    cmp    eax,0x61
(gdb) stepi
(gdb) info registers
  rax 0x6c               108                    r8  0x6571a0           6648224              * rip    0x7ff71816145b     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x202              [ IF ]
  rcx 0x7ff718163004     140699237756932        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x45    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 108 (in hex `0x6c`), with the number 97 (in hex `0x61`). Secretly it subtracts: 108 − 97 = 11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff718161458` and is now `0x7ff71816145b`. The instruction is 3 bytes long (`83 f8 61`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 238, line 46: `jb .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x7ff71816145b <To_Upper.To_Upper_Next+11>:    jb     0x7ff718161465 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x6c               108                    r8  0x6571a0           6648224              * rip    0x7ff71816145d     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112                eflags 0x202              [ IF ]
  rcx 0x7ff718163004     140699237756932        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x45    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff71816145b` and is now `0x7ff71816145d`. The instruction is 2 bytes long (`72 08`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 238, line 47: `cmp eax, 'z'`

*is it behind z?*

```text
(gdb) x/i $rip
=> 0x7ff71816145d <To_Upper.To_Upper_Next+13>:    cmp    eax,0x7a
(gdb) stepi
(gdb) info registers
  rax 0x6c               108                    r8  0x6571a0           6648224              * rip    0x7ff718161460     <To_Upper.To_Upper_…
  rbx 0x7ff718167040     140699237773376        r9  0x653698           6633112              * eflags 0x283              [ CF SF IF ]
  rcx 0x7ff718163004     140699237756932        r10 0x1f52479e2579     34438249325945         cs     0x33               51
  rdx 0x64ded0           6610640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64ded0           6610640                es     0x2b               43
  rbp 0x7ff718167048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x64de50           6610512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71816147b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff718167040    0x0000000000000001
0x5ffe88:    0x00007ff7181610c9    0x00007ff700000002
(gdb) x/26xb 0x7ff718163000
0x7ff718163000 <__data_start__>:    0x4c    0x45    0x56    0x45    0x6c    0x20    0x37    0x3a
0x7ff718163008 <__data_start__+8>:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x7ff718163010 <__data_start__+16>:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x7ff718163018 <__data_start__+24>:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 108 (in hex `0x6c`), with the number 122 (in hex `0x7a`). Secretly it subtracts: 108 − 122 = -14. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff71816145d` and is now `0x7ff718161460`. The instruction is 3 bytes long (`83 f8 7a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 46 of the 238 steps of `upper`.** You find all of them in the extra book [35-text.pdf](../textbook/steps/35-text.pdf).

---

## More Programs

The extra book [35-text.pdf](../textbook/steps/35-text.pdf) shows the steps of the other programs of this chapter, too: `broken` (8), `digits6` (50), `fixed` (8), `length8` (101), `order` (67), `palindrome` (67), `secret` (518).

[Back to Week 48](WEEK048.md)
