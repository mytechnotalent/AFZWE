# Week 5a: Every Line and Every Step in GDB

This is the second notebook of [Week 5](WEEK005.md), *Gates: Building NOT and NAND from Transistors*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `gates.asm`: the source code

```nasm
;
; FILE: gates.asm
;
; DESCRIPTION:
; Builds AND, OR and XOR from nothing but NAND gates.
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
Text_Title:
  db        "a  b  nand and  or   xor", 10, 0                   ; names of the columns
Text_Inputs:
  db        "%d  %d  ", 0                                       ; the two inputs
Text_Bit:
  db        "%d    ", 0                                         ; one result
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Works like a NAND gate.
;
; @details The result is 0 only if both inputs are 1.
;
; @param   eax  first bit
; @param   ecx  second bit
; @retval  eax  result
;
Nand:
.Nand_Start:
  and       eax, ecx                                            ; 1 only if both are 1
  xor       eax, 1                                              ; turn it around
  ret                                                           ; return to caller

;
; @brief   Shows one result.
;
; @details None
;
; @param   eax  bit
; @retval  None
;
Show:
.Show_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       edx, eax                                            ; load the bit
  lea       rcx, [Text_Bit]                                     ; load address of the text
  call      printf                                              ; show it
.Show_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Shows the results of four gates for all inputs.
;
; @details ebx is input a, r12d is input b, r13d is the result of the first gate.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rcx, [Text_Title]                                   ; load address of the names
  call      printf                                              ; show them
  xor       ebx, ebx                                            ; a is 0
  xor       r12d, r12d                                          ; b is 0
.main_Inputs:
  lea       rcx, [Text_Inputs]                                  ; load address of the text
  mov       edx, ebx                                            ; load a
  mov       r8d, r12d                                           ; load b
  call      printf                                              ; show both
.main_Nand:
  mov       eax, ebx                                            ; load a
  mov       ecx, r12d                                           ; load b
  call      Nand                                                ; one gate
  mov       r13d, eax                                           ; keep the result
  call      Show                                                ; show it
.main_And:
  mov       eax, r13d                                           ; load the result of NAND
  mov       ecx, r13d                                           ; load it again
  call      Nand                                                ; a second gate turns it around
  call      Show                                                ; show it
.main_Or:
  mov       eax, ebx                                            ; load a
  mov       ecx, ebx                                            ; load a again
  call      Nand                                                ; turn a around
  mov       edx, eax                                            ; keep it
  mov       eax, r12d                                           ; load b
  mov       ecx, r12d                                           ; load b again
  call      Nand                                                ; turn b around
  mov       ecx, edx                                            ; load the turned a
  call      Nand                                                ; the third gate makes OR
  call      Show                                                ; show it
.main_Xor:
  mov       eax, ebx                                            ; load a
  mov       ecx, r13d                                           ; load the result of NAND
  call      Nand                                                ; second gate
  mov       edx, eax                                            ; keep it
  mov       eax, r12d                                           ; load b
  mov       ecx, r13d                                           ; load the result of NAND
  call      Nand                                                ; third gate
  mov       ecx, edx                                            ; load the second result
  call      Nand                                                ; the fourth gate makes XOR
  call      Show                                                ; show it
.main_Next:
  lea       rcx, [Text_End]                                     ; load address of the new line
  call      printf                                              ; show it
  xor       r12d, 1                                             ; change b
  jnz       .main_Inputs                                        ; repeat if b is 1 now
  xor       ebx, 1                                              ; change a
  jnz       .main_Inputs                                        ; repeat if a is 1 now
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                          | **What it does**                                             |
| -------- | --------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                     | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                   | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                     | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                   | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text_Title:`                     | A name for the memory that follows. In the code, `Text_Title` is the address of its first byte, and `[Text_Title]` is what lies there. |
| 24       | `db "a b nand and or xor", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 25       | `Text_Inputs:`                    | A name for the memory that follows. In the code, `Text_Inputs` is the address of its first byte, and `[Text_Inputs]` is what lies there. |
| 26       | `db "%d %d ", 0`                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 27       | `Text_Bit:`                       | A name for the memory that follows. In the code, `Text_Bit` is the address of its first byte, and `[Text_Bit]` is what lies there. |
| 28       | `db "%d ", 0`                     | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 29       | `Text_End:`                       | A name for the memory that follows. In the code, `Text_End` is the address of its first byte, and `[Text_End]` is what lies there. |
| 30       | `db 10, 0`                        | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 36       | `section .text`                   | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `Nand:`                           | The function `Nand` begins here. What it does: Works like a NAND gate. |
| 48       | `.Nand_Start:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Nand_Start`. |
| 49       | `and eax, ecx`                    | It keeps the bits of `eax` where the number in `ecx` also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 50       | `xor eax, 1`                      | It turns every bit of `eax` around where the number 1 has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 51       | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 61       | `Show:`                           | The function `Show` begins here. What it does: Shows one result. |
| 62       | `.Show_Push_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Push_Registers`. |
| 63       | `sub rsp, 40`                     | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `mov edx, eax`                    | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 65       | `lea rcx, [Text_Bit]`             | It works out the address of `Text_Bit` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `call printf`                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 67       | `.Show_Pop_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pop_Registers`. |
| 68       | `add rsp, 40`                     | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 69       | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 79       | `main:`                           | The function `main` begins here. What it does: Shows the results of four gates for all inputs. |
| 80       | `.main_Push_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 81       | `push rbx`                        | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 82       | `push r12`                        | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 83       | `push r13`                        | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 84       | `sub rsp, 32`                     | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 85       | `lea rcx, [Text_Title]`           | It works out the address of `Text_Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 86       | `call printf`                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 87       | `xor ebx, ebx`                    | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 88       | `xor r12d, r12d`                  | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 89       | `.main_Inputs:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Inputs`. |
| 90       | `lea rcx, [Text_Inputs]`          | It works out the address of `Text_Inputs` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 91       | `mov edx, ebx`                    | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 92       | `mov r8d, r12d`                   | It copies the number in `r12d` into `r8d`. `r12d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 93       | `call printf`                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 94       | `.main_Nand:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Nand`. |
| 95       | `mov eax, ebx`                    | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 96       | `mov ecx, r12d`                   | It copies the number in `r12d` into `ecx`. `r12d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 97       | `call Nand`                       | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 98       | `mov r13d, eax`                   | It copies the number in `eax` into `r13d`. `eax` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 99       | `call Show`                       | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows one result. |
| 100      | `.main_And:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_And`. |
| 101      | `mov eax, r13d`                   | It copies the number in `r13d` into `eax`. `r13d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 102      | `mov ecx, r13d`                   | It copies the number in `r13d` into `ecx`. `r13d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 103      | `call Nand`                       | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 104      | `call Show`                       | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows one result. |
| 105      | `.main_Or:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Or`. |
| 106      | `mov eax, ebx`                    | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 107      | `mov ecx, ebx`                    | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 108      | `call Nand`                       | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 109      | `mov edx, eax`                    | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 110      | `mov eax, r12d`                   | It copies the number in `r12d` into `eax`. `r12d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 111      | `mov ecx, r12d`                   | It copies the number in `r12d` into `ecx`. `r12d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 112      | `call Nand`                       | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 113      | `mov ecx, edx`                    | It copies the number in `edx` into `ecx`. `edx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 114      | `call Nand`                       | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 115      | `call Show`                       | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows one result. |
| 116      | `.main_Xor:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Xor`. |
| 117      | `mov eax, ebx`                    | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 118      | `mov ecx, r13d`                   | It copies the number in `r13d` into `ecx`. `r13d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 119      | `call Nand`                       | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 120      | `mov edx, eax`                    | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 121      | `mov eax, r12d`                   | It copies the number in `r12d` into `eax`. `r12d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 122      | `mov ecx, r13d`                   | It copies the number in `r13d` into `ecx`. `r13d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 123      | `call Nand`                       | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 124      | `mov ecx, edx`                    | It copies the number in `edx` into `ecx`. `edx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 125      | `call Nand`                       | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 126      | `call Show`                       | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows one result. |
| 127      | `.main_Next:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 128      | `lea rcx, [Text_End]`             | It works out the address of `Text_End` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 129      | `call printf`                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 130      | `xor r12d, 1`                     | It turns every bit of `r12d` around where the number 1 has a 1, and leaves the others alone. Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 131      | `jnz .main_Inputs`                | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Inputs`. If no, it simply goes on with the next line. |
| 132      | `xor ebx, 1`                      | It turns every bit of `ebx` around where the number 1 has a 1, and leaves the others alone. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 133      | `jnz .main_Inputs`                | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Inputs`. If no, it simply goes on with the next line. |
| 134      | `.main_Pop_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 135      | `xor eax, eax`                    | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 136      | `add rsp, 32`                     | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 137      | `pop r13`                         | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 138      | `pop r12`                         | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 139      | `pop rbx`                         | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 140      | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `gates` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK005
PS> nasm -f win64 gates.asm
PS> gcc gates.obj -o gates.exe
PS> gdb -q .\gates.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7e045146d in main ()
(gdb) x/i $rip
=> 0x7ff7e045146d <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 5 gates
```

#### Step 1 of 358, line 81: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e045146d <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e0457170     140702596297072        r8  0x8071e0           8417760              * rip    0x7ff7e045146e     <main+1>
  rbx 0x7ff7e0457040     140702596296768        r9  0x8036f8           8402680                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5687c7e1939      5946323376441          cs     0x33               51
  rdx 0x7fdef0           8380144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7e0451530
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7e0457040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7e045146d` and is now `0x7ff7e045146e`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e0457040`.

#### Step 2 of 358, line 82: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e045146e <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e0457170     140702596297072        r8  0x8071e0           8417760              * rip    0x7ff7e0451470     <main+3>
  rbx 0x7ff7e0457040     140702596296768        r9  0x8036f8           8402680                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5687c7e1939      5946323376441          cs     0x33               51
  rdx 0x7fdef0           8380144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
0x5ffe88:    0x00007ff7e04510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7e0451530    0x00000000005ffedc
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7e045146e` and is now `0x7ff7e0451470`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 358, line 83: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451470 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e0457170     140702596297072        r8  0x8071e0           8417760              * rip    0x7ff7e0451472     <main+5>
  rbx 0x7ff7e0457040     140702596296768        r9  0x8036f8           8402680                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5687c7e1939      5946323376441          cs     0x33               51
  rdx 0x7fdef0           8380144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7e0451530
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 8380144 (in hex `0x7fdef0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff7e0451470` and is now `0x7ff7e0451472`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `f0 de 7f 00 00 00 00 00`. As a number that is 8380144 (in hex `0x7fdef0`).

#### Step 4 of 358, line 84: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451472 <main+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e0457170     140702596297072        r8  0x8071e0           8417760              * rip    0x7ff7e0451476     <main+9>
  rbx 0x7ff7e0457040     140702596296768        r9  0x8036f8           8402680                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5687c7e1939      5946323376441          cs     0x33               51
  rdx 0x7fdef0           8380144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6291056 (in hex `0x5ffe70`). The processor calculates 6291056 − 32 = 6291024 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe50`. `rip` was `0x7ff7e0451472` and is now `0x7ff7e0451476`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 358, line 85: `lea rcx, [Text_Title]`

*load address of the names*

```text
(gdb) x/i $rip
=> 0x7ff7e0451476 <main+9>:    lea    rcx,[rip+0x1b83]        # 0x7ff7e0453000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e0457170     140702596297072        r8  0x8071e0           8417760              * rip    0x7ff7e045147d     <main+16>
  rbx 0x7ff7e0457040     140702596296768        r9  0x8036f8           8402680                eflags 0x206              [ PF IF ]
* rcx 0x7ff7e0453000     140702596280320        r10 0x5687c7e1939      5946323376441          cs     0x33               51
  rdx 0x7fdef0           8380144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e0453000` goes into `rcx`. This is the address of `Text_Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7e0453000`. `rip` was `0x7ff7e0451476` and is now `0x7ff7e045147d`. The instruction is 7 bytes long (`48 8d 0d 83 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 358, line 86: `call printf`

*show them*

```text
(gdb) x/i $rip
=> 0x7ff7e045147d <main+16>:    call   0x7ff7e0452680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x19               25                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451482     <main+21>
  rbx 0x7ff7e0457040     140702596296768      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x00000000007fdef0
0x5ffe60:    0x00000000008071e0    0x00000000008036f8
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 25 (in hex `0x19`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7e0457170` and is now `0x19`. `rcx` was `0x7ff7e0453000` and is now `0x5ffda0`. `rdx` was `0x7fdef0` and is now `0x10000`. `r8` was `0x8071e0` and is now `0x7ffffffffffffffc`. `r9` was `0x8036f8` and is now `0x2042`. `r10` was `0x5687c7e1939` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff7e045147d` and is now `0x7ff7e0451482`. The instruction is 5 bytes long (`e8 fe 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 358, line 87: `xor ebx, ebx`

*a is 0*

```text
(gdb) x/i $rip
=> 0x7ff7e0451482 <main+21>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451484     <main+23>
* rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x00000000007fdef0
0x5ffe60:    0x00000000008071e0    0x00000000008036f8
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0xe0457040` (with a sign that is -532320192).
- **Registers:**  `rbx` was `0x7ff7e0457040` and is now `0x0`. `rip` was `0x7ff7e0451482` and is now `0x7ff7e0451484`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 358, line 88: `xor r12d, r12d`

*b is 0*

```text
(gdb) x/i $rip
=> 0x7ff7e0451484 <main+23>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451487     <main.main_Inputs>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x00000000007fdef0
0x5ffe60:    0x00000000008071e0    0x00000000008036f8
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `1`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff7e0451484` and is now `0x7ff7e0451487`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 358, line 90: `lea rcx, [Text_Inputs]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff7e0451487 <main.main_Inputs>:    lea    rcx,[rip+0x1b8c]        # 0x7ff7e045301a <Text_Inputs>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045148e     <main.main_Inputs+7>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7e045301a     140702596280346        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x00000000007fdef0
0x5ffe60:    0x00000000008071e0    0x00000000008036f8
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e045301a` goes into `rcx`. This is the address of `Text_Inputs`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7e045301a`. `rip` was `0x7ff7e0451487` and is now `0x7ff7e045148e`. The instruction is 7 bytes long (`48 8d 0d 8c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 358, line 91: `mov edx, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x7ff7e045148e <main.main_Inputs+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451490     <main.main_Inputs+9>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7e045301a     140702596280346        r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x00000000007fdef0
0x5ffe60:    0x00000000008071e0    0x00000000008036f8
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7e045148e` and is now `0x7ff7e0451490`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 358, line 92: `mov r8d, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x7ff7e0451490 <main.main_Inputs+9>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x19               25                   * r8  0x0                0                    * rip    0x7ff7e0451493     <main.main_Inputs+1…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7e045301a     140702596280346        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x00000000007fdef0
0x5ffe60:    0x00000000008071e0    0x00000000008036f8
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `0`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff7e0451490` and is now `0x7ff7e0451493`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 358, line 93: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff7e0451493 <main.main_Inputs+12>:    call   0x7ff7e0452680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451498     <main.main_Nand>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x19` and is now `0x6`. `rcx` was `0x7ff7e045301a` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x1` and is now `0x5ffa6f`. `rip` was `0x7ff7e0451493` and is now `0x7ff7e0451498`. The instruction is 5 bytes long (`e8 e8 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 358, line 95: `mov eax, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x7ff7e0451498 <main.main_Nand>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045149a     <main.main_Nand+2>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `6`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x6` and is now `0x0`. `rip` was `0x7ff7e0451498` and is now `0x7ff7e045149a`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 358, line 96: `mov ecx, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x7ff7e045149a <main.main_Nand+2>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045149d     <main.main_Nand+5>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `0`. Before, `ecx` held `0x5ffda0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x0`. `rip` was `0x7ff7e045149a` and is now `0x7ff7e045149d`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 358, line 97: `call Nand`

*one gate*

```text
(gdb) x/i $rip
=> 0x7ff7e045149d <main.main_Nand+5>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514a2    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514a2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e045149d` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `a2 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514a2`.

#### Step 16 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514a2    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514a2    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514a2     <main.main_Nand+10>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fdef0           8380144                es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514a2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514a2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `a2 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 19 of 358, line 98: `mov r13d, eax`

*keep the result*

```text
(gdb) x/i $rip
=> 0x7ff7e04514a2 <main.main_Nand+10>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514a5     <main.main_Nand+13>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. Before, `r13d` held `0x7fdef0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x7fdef0` and is now `0x1`. `rip` was `0x7ff7e04514a2` and is now `0x7ff7e04514a5`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 358, line 99: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e04514a5 <main.main_Nand+13>:    call   0x7ff7e0451456 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451456     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514aa    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514aa`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514a5` and is now `0x7ff7e0451456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `aa 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514aa`.

#### Step 21 of 358, line 63: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451456 <Show.Show_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145a     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe58
0x5ffe30:    0x0000000000000000    0x0000000000000001
0x5ffe40:    0x000000000000003e    0x00007ff7e04514aa
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff7e0451456` and is now `0x7ff7e045145a`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 358, line 64: `mov edx, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x7ff7e045145a <Show.Show_Push_Registers+4>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145c     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe58
0x5ffe30:    0x0000000000000000    0x0000000000000001
0x5ffe40:    0x000000000000003e    0x00007ff7e04514aa
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7e045145a` and is now `0x7ff7e045145c`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 358, line 65: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff7e045145c <Show.Show_Push_Registers+6>:    lea    rcx,[rip+0x1bc0]        # 0x7ff7e0453023 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451463     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7e0453023     140702596280355        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe58
0x5ffe30:    0x0000000000000000    0x0000000000000001
0x5ffe40:    0x000000000000003e    0x00007ff7e04514aa
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e0453023` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff7e0453023`. `rip` was `0x7ff7e045145c` and is now `0x7ff7e0451463`. The instruction is 7 bytes long (`48 8d 0d c0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 358, line 66: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e0451463 <Show.Show_Push_Registers+13>:    call   0x7ff7e0452680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451468     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000001
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514aa
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x5`. `rcx` was `0x7ff7e0453023` and is now `0x5ffd70`. `rdx` was `0x1` and is now `0x10000`. `r10` was `0x5ffa6f` and is now `0x5ffa3f`. `r11` was `0x5ffca0` and is now `0x5ffc70`. `rip` was `0x7ff7e0451463` and is now `0x7ff7e0451468`. The instruction is 5 bytes long (`e8 18 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 358, line 68: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451468 <Show.Show_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045146c     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514aa    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff7e0451468` and is now `0x7ff7e045146c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 26 of 358, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e045146c <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514aa     <main.main_And>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514aa`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e045146c` and is now `0x7ff7e04514aa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `aa 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 27 of 358, line 101: `mov eax, r13d`

*load the result of NAND*

```text
(gdb) x/i $rip
=> 0x7ff7e04514aa <main.main_And>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514ad     <main.main_And+3>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is `1`. Before, `eax` held `5`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5` and is now `0x1`. `rip` was `0x7ff7e04514aa` and is now `0x7ff7e04514ad`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 358, line 102: `mov ecx, r13d`

*load it again*

```text
(gdb) x/i $rip
=> 0x7ff7e04514ad <main.main_And+3>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514b0     <main.main_And+6>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `1`. Before, `ecx` held `0x5ffd70`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x1`. `rip` was `0x7ff7e04514ad` and is now `0x7ff7e04514b0`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 358, line 103: `call Nand`

*a second gate turns it around*

```text
(gdb) x/i $rip
=> 0x7ff7e04514b0 <main.main_And+6>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514b5    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514b5`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514b0` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `b5 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514b5`.

#### Step 30 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514b5    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514b5    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514b5     <main.main_And+11>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514b5`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514b5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `b5 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 33 of 358, line 104: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e04514b5 <main.main_And+11>:    call   0x7ff7e0451456 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451456     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514ba    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514ba`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514b5` and is now `0x7ff7e0451456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `ba 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514ba`.

#### Step 34 of 358, line 63: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451456 <Show.Show_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145a     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000001
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514ba
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff7e0451456` and is now `0x7ff7e045145a`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 35 of 358, line 64: `mov edx, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x7ff7e045145a <Show.Show_Push_Registers+4>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145c     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000001
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514ba
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7e045145a` and is now `0x7ff7e045145c`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 358, line 65: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff7e045145c <Show.Show_Push_Registers+6>:    lea    rcx,[rip+0x1bc0]        # 0x7ff7e0453023 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451463     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7e0453023     140702596280355        r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000001
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514ba
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e0453023` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7e0453023`. `rip` was `0x7ff7e045145c` and is now `0x7ff7e0451463`. The instruction is 7 bytes long (`48 8d 0d c0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 358, line 66: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e0451463 <Show.Show_Push_Registers+13>:    call   0x7ff7e0452680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451468     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514ba
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x7ff7e0453023` and is now `0x5ffd70`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff7e0451463` and is now `0x7ff7e0451468`. The instruction is 5 bytes long (`e8 18 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 358, line 68: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451468 <Show.Show_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045146c     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514ba    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff7e0451468` and is now `0x7ff7e045146c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 39 of 358, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e045146c <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514ba     <main.main_Or>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514ba`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e045146c` and is now `0x7ff7e04514ba`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `ba 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 40 of 358, line 106: `mov eax, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x7ff7e04514ba <main.main_Or>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514bc     <main.main_Or+2>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `5`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5` and is now `0x0`. `rip` was `0x7ff7e04514ba` and is now `0x7ff7e04514bc`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 358, line 107: `mov ecx, ebx`

*load a again*

```text
(gdb) x/i $rip
=> 0x7ff7e04514bc <main.main_Or+2>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514be     <main.main_Or+4>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `0`. Before, `ecx` held `0x5ffd70`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x0`. `rip` was `0x7ff7e04514bc` and is now `0x7ff7e04514be`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 358, line 108: `call Nand`

*turn a around*

```text
(gdb) x/i $rip
=> 0x7ff7e04514be <main.main_Or+4>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514c3    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514c3`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514be` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `c3 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514c3`.

#### Step 43 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514c3    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514c3    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514c3     <main.main_Or+9>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514c3`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514c3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `c3 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 358, line 109: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff7e04514c3 <main.main_Or+9>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514c5     <main.main_Or+11>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7e04514c3` and is now `0x7ff7e04514c5`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 358, line 110: `mov eax, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x7ff7e04514c5 <main.main_Or+11>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514c8     <main.main_Or+14>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `0`. Before, `eax` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7e04514c5` and is now `0x7ff7e04514c8`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 358, line 111: `mov ecx, r12d`

*load b again*

```text
(gdb) x/i $rip
=> 0x7ff7e04514c8 <main.main_Or+14>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514cb     <main.main_Or+17>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7e04514c8` and is now `0x7ff7e04514cb`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 358, line 112: `call Nand`

*turn b around*

```text
(gdb) x/i $rip
=> 0x7ff7e04514cb <main.main_Or+17>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514d0    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514d0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514cb` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `d0 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514d0`.

#### Step 50 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514d0    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514d0    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514d0     <main.main_Or+22>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514d0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514d0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `d0 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 358, line 113: `mov ecx, edx`

*load the turned a*

```text
(gdb) x/i $rip
=> 0x7ff7e04514d0 <main.main_Or+22>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514d2     <main.main_Or+24>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x7ff7e04514d0` and is now `0x7ff7e04514d2`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 358, line 114: `call Nand`

*the third gate makes OR*

```text
(gdb) x/i $rip
=> 0x7ff7e04514d2 <main.main_Or+24>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514d7    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514d7`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514d2` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `d7 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514d7`.

#### Step 55 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514d7    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514d7    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514d7     <main.main_Or+29>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514d7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514d7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `d7 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 58 of 358, line 115: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e04514d7 <main.main_Or+29>:    call   0x7ff7e0451456 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451456     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514dc    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514dc`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514d7` and is now `0x7ff7e0451456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `dc 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514dc`.

#### Step 59 of 358, line 63: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451456 <Show.Show_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145a     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514dc
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff7e0451456` and is now `0x7ff7e045145a`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 60 of 358, line 64: `mov edx, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x7ff7e045145a <Show.Show_Push_Registers+4>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145c     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514dc
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. Before, `edx` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff7e045145a` and is now `0x7ff7e045145c`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 358, line 65: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff7e045145c <Show.Show_Push_Registers+6>:    lea    rcx,[rip+0x1bc0]        # 0x7ff7e0453023 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451463     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7e0453023     140702596280355        r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514dc
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e0453023` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7e0453023`. `rip` was `0x7ff7e045145c` and is now `0x7ff7e0451463`. The instruction is 7 bytes long (`48 8d 0d c0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 358, line 66: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e0451463 <Show.Show_Push_Registers+13>:    call   0x7ff7e0452680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451468     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514dc
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x7ff7e0453023` and is now `0x5ffd70`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff7e0451463` and is now `0x7ff7e0451468`. The instruction is 5 bytes long (`e8 18 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 358, line 68: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451468 <Show.Show_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045146c     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514dc    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff7e0451468` and is now `0x7ff7e045146c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 64 of 358, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e045146c <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514dc     <main.main_Xor>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514dc`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e045146c` and is now `0x7ff7e04514dc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `dc 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 65 of 358, line 117: `mov eax, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x7ff7e04514dc <main.main_Xor>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514de     <main.main_Xor+2>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `5`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5` and is now `0x0`. `rip` was `0x7ff7e04514dc` and is now `0x7ff7e04514de`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 358, line 118: `mov ecx, r13d`

*load the result of NAND*

```text
(gdb) x/i $rip
=> 0x7ff7e04514de <main.main_Xor+2>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514e1     <main.main_Xor+5>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `1`. Before, `ecx` held `0x5ffd70`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x1`. `rip` was `0x7ff7e04514de` and is now `0x7ff7e04514e1`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 358, line 119: `call Nand`

*second gate*

```text
(gdb) x/i $rip
=> 0x7ff7e04514e1 <main.main_Xor+5>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514e6    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514e6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514e1` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `e6 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514e6`.

#### Step 68 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514e6    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514e6    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514e6     <main.main_Xor+10>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514e6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514e6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `e6 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 71 of 358, line 120: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff7e04514e6 <main.main_Xor+10>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514e8     <main.main_Xor+12>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7e04514e6` and is now `0x7ff7e04514e8`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 71 of the 358 steps of `gates`.** You find all of them in the extra book [05-gates.pdf](../textbook/steps/05-gates.pdf).

The other steps follow in [Week 6a](../WEEK006/WEEK006a.md).

---

[Back to Week 5](WEEK005.md)
