# Week 52a: Every Line and Every Step in GDB

This is the second notebook of [Week 52](WEEK052.md), *Build Your Own Heap: A Tiny Allocator and a Label on Every Room*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `line.asm`: the source code

```nasm
;
; FILE: line.asm
;
; DESCRIPTION:
; A tiny heap that only moves on.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

SIZE                          equ 256                           ; bytes of the big block

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Used:
  dd        0                                                   ; bytes that are used already
Text:
  db        "%3d bytes: place %d", 10, 0                        ; line for one room

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Block:
  resb      SIZE                                                ; the big block

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a room from the big block.
;
; @details It only moves one address on. Every room begins at a multiple of 16.
;
; @param   ecx  how many bytes
; @retval  rax  address of the room, or 0 if the block is full
;
Give:
.Give_Round:
  lea       eax, [rcx+15]                                       ; expect a rest
  and       eax, ~15                                            ; round up to a multiple of 16
  mov       r10d, [Used]                                        ; load how much is used
  add       eax, r10d                                           ; add the new room
  cmp       eax, SIZE                                           ; does it fit?
  ja        .Give_Full                                          ; no, the block is full
  mov       [Used], eax                                         ; keep the new end
  lea       rax, [Block]                                        ; load address of the block
  add       rax, r10                                            ; the room begins at the old end
  ret                                                           ; return to caller
.Give_Full:
  xor       eax, eax                                            ; there is no room
  ret                                                           ; return to caller

;
; @brief   Asks for a room and shows where it lies.
;
; @details -1 means that there was none.
;
; @param   ecx  how many bytes
; @retval  rax  address of the room
;
Show_Room:
.Show_Room_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the size
  call      Give                                                ; ask for a room
  mov       r12, rax                                            ; keep the address
  mov       r8d, -1                                             ; expect that there is none
  cmp       r12, 0                                              ; is there one?
  je        .Show_Room_Show                                     ; no, show it
  lea       r10, [Block]                                        ; load address of the block
  sub       rax, r10                                            ; how far is it from the start?
  mov       r8d, eax                                            ; load the place
.Show_Room_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the size
  call      printf                                              ; show it
  mov       rax, r12                                            ; load the address
.Show_Room_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks for four rooms.
;
; @details The last wish is too large for the rest.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 10                                             ; load the size
  call      Show_Room                                           ; ask for a room
  mov       ecx, 40                                             ; load the size
  call      Show_Room                                           ; ask for a room
  mov       ecx, 100                                            ; load the size
  call      Show_Room                                           ; ask for a room
  mov       ecx, 200                                            ; load the size
  call      Show_Room                                           ; ask for a room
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
| 18       | `SIZE equ 256`                    | It gives a number a name: `SIZE` means `256` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                   | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Used:`                           | A name for the memory that follows. In the code, `Used` is the address of its first byte, and `[Used]` is what lies there. |
| 26       | `dd 0`                            | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                           | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "%3d bytes: place %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .bss`                    | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 35       | `alignb 16`                       | It leaves bytes empty until the address is divisible by 16.  |
| 36       | `Block:`                          | A name for the memory that follows. In the code, `Block` is the address of its first byte, and `[Block]` is what lies there. |
| 37       | `resb SIZE`                       | It reserves room in memory: `SIZE` times 1 byte. It is 0 when the program starts. |
| 43       | `section .text`                   | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 53       | `Give:`                           | The function `Give` begins here. What it does: Gives a room from the big block. |
| 54       | `.Give_Round:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Round`. |
| 55       | `lea eax, [rcx+15]`               | It works out the address in `rcx` plus 15 and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `and eax, ~15`                    | It keeps the bits of `eax` where the number `~15` also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 57       | `mov r10d, [Used]`                | It goes to the memory at the place that is called `Used`, reads 4 bytes and copies them into `r10d`. The memory keeps its number. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 58       | `add eax, r10d`                   | It adds the number in `r10d` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 59       | `cmp eax, SIZE`                   | It compares the number in `eax` (4 bytes) with the number `SIZE` (that is 256). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 60       | `ja .Give_Full`                   | It asks: was the first number above the second, without a sign? The flags know it: yes means CF is 0 and ZF is 0. If yes, the program goes on at `.Give_Full`. If no, it simply goes on with the next line. |
| 61       | `mov [Used], eax`                 | It copies the number in `eax` into the memory at the place that is called `Used` (4 bytes). The old number there is gone. No flag changes. |
| 62       | `lea rax, [Block]`                | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `add rax, r10`                    | It adds the number in `r10` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 64       | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 65       | `.Give_Full:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Full`. |
| 66       | `xor eax, eax`                    | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 77       | `Show_Room:`                      | The function `Show_Room` begins here. What it does: Asks for a room and shows where it lies. |
| 78       | `.Show_Room_Push_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Room_Push_Registers`. |
| 79       | `push rbx`                        | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 80       | `push r12`                        | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 81       | `sub rsp, 40`                     | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 82       | `mov ebx, ecx`                    | It copies the number in `ecx` into `ebx`. `ecx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 83       | `call Give`                       | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Gives a room from the big block. |
| 84       | `mov r12, rax`                    | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 85       | `mov r8d, -1`                     | It puts the number -1 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 86       | `cmp r12, 0`                      | It compares the number in `r12` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 87       | `je .Show_Room_Show`              | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Show_Room_Show`. If no, it simply goes on with the next line. |
| 88       | `lea r10, [Block]`                | It works out the address of `Block` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 89       | `sub rax, r10`                    | It subtracts the number in `r10` from `rax` (8 bytes). The difference stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 90       | `mov r8d, eax`                    | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 91       | `.Show_Room_Show:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Room_Show`. |
| 92       | `lea rcx, [Text]`                 | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `mov edx, ebx`                    | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 94       | `call printf`                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 95       | `mov rax, r12`                    | It copies the number in `r12` into `rax`. `r12` keeps its number, the old number in `rax` is gone. No flag changes. |
| 96       | `.Show_Room_Pop_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Room_Pop_Registers`. |
| 97       | `add rsp, 40`                     | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 98       | `pop r12`                         | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 99       | `pop rbx`                         | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 100      | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 110      | `main:`                           | The function `main` begins here. What it does: Asks for four rooms. |
| 111      | `.main_Push_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 112      | `sub rsp, 40`                     | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 113      | `mov ecx, 10`                     | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 114      | `call Show_Room`                  | It calls the function `Show_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Room`. When `Show_Room` is done, its `ret` comes back to the next line. What `Show_Room` does: Asks for a room and shows where it lies. |
| 115      | `mov ecx, 40`                     | It puts the number 40 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 116      | `call Show_Room`                  | It calls the function `Show_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Room`. When `Show_Room` is done, its `ret` comes back to the next line. What `Show_Room` does: Asks for a room and shows where it lies. |
| 117      | `mov ecx, 100`                    | It puts the number 100 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 118      | `call Show_Room`                  | It calls the function `Show_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Room`. When `Show_Room` is done, its `ret` comes back to the next line. What `Show_Room` does: Asks for a room and shows where it lies. |
| 119      | `mov ecx, 200`                    | It puts the number 200 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 120      | `call Show_Room`                  | It calls the function `Show_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Room`. When `Show_Room` is done, its `ret` comes back to the next line. What `Show_Room` does: Asks for a room and shows where it lies. |
| 121      | `.main_Pop_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 122      | `xor eax, eax`                    | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 123      | `add rsp, 40`                     | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 124      | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `line` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK052
PS> nasm -f win64 line.asm
PS> gcc line.obj -o line.exe
PS> gdb -q .\line.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6172314be in main ()
(gdb) x/i $rip
=> 0x7ff6172314be <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 52 line
```

#### Step 1 of 127, line 112: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314be <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237270     140694926881392        r8  0x6a71c0           6975936              * rip    0x7ff6172314c2     <main+4>
  rbx 0x7ff617237140     140694926881088        r9  0x6a36d8           6960856                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6cadb09eb66c     119493248333420        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff6172314be` and is now `0x7ff6172314c2`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 127, line 113: `mov ecx, 10`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff6172314c2 <main+4>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237270     140694926881392        r8  0x6a71c0           6975936              * rip    0x7ff6172314c7     <main+9>
  rbx 0x7ff617237140     140694926881088        r9  0x6a36d8           6960856                eflags 0x206              [ PF IF ]
* rcx 0xa                10                     r10 0x6cadb09eb66c     119493248333420        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0xa`. `rip` was `0x7ff6172314c2` and is now `0x7ff6172314c7`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 127, line 114: `call Show_Room`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff6172314c7 <main+9>:    call   0x7ff61723147b <Show_Room.Show_Room_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237270     140694926881392        r8  0x6a71c0           6975936              * rip    0x7ff61723147b     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x6a36d8           6960856                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x6cadb09eb66c     119493248333420        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6172314cc    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
0x5ffe88:    0x00007ff6172310c9    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6172314cc`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6172314c7` and is now `0x7ff61723147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `cc 14 23 17 f6 7f 00 00`. As a number that is `0x7ff6172314cc`.

#### Step 4 of 127, line 79: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff61723147b <Show_Room.Show_Room_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237270     140694926881392        r8  0x6a71c0           6975936              * rip    0x7ff61723147c     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x6a36d8           6960856                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x6cadb09eb66c     119493248333420        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff617237140` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff61723147b` and is now `0x7ff61723147c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 71 23 17 f6 7f 00 00`. As a number that is `0x7ff617237140`.

#### Step 5 of 127, line 80: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff61723147c <Show_Room.Show_Room_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237270     140694926881392        r8  0x6a71c0           6975936              * rip    0x7ff61723147e     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x6a36d8           6960856                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x6cadb09eb66c     119493248333420        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff617237140
0x5ffe58:    0x00007ff6172314cc    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff61723147c` and is now `0x7ff61723147e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 6 of 127, line 81: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff61723147e <Show_Room.Show_Room_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237270     140694926881392        r8  0x6a71c0           6975936              * rip    0x7ff617231482     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x6a36d8           6960856              * eflags 0x202              [ IF ]
  rcx 0xa                10                     r10 0x6cadb09eb66c     119493248333420        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff61723147e` and is now `0x7ff617231482`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 7 of 127, line 82: `mov ebx, ecx`

*keep the size*

```text
(gdb) x/i $rip
=> 0x7ff617231482 <Show_Room.Show_Room_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237270     140694926881392        r8  0x6a71c0           6975936              * rip    0x7ff617231484     <Show_Room.Show_Roo…
* rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x202              [ IF ]
  rcx 0xa                10                     r10 0x6cadb09eb66c     119493248333420        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 10 (in hex `0xa`). Before, `ebx` held `0x17237140`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff617237140` and is now `0xa`. `rip` was `0x7ff617231482` and is now `0x7ff617231484`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 127, line 83: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff617231484 <Show_Room.Show_Room_Push_Registers+9>:    call   0x7ff617231450 <Give.Give_Round>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237270     140694926881392        r8  0x6a71c0           6975936              * rip    0x7ff617231450     <Give.Give_Round>
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x202              [ IF ]
  rcx 0xa                10                     r10 0x6cadb09eb66c     119493248333420        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff617231489`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe18`. `rip` was `0x7ff617231484` and is now `0x7ff617231450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe18`, holds `89 14 23 17 f6 7f 00 00`. As a number that is `0x7ff617231489`.

#### Step 9 of 127, line 55: `lea eax, [rcx+15]`

*expect a rest*

```text
(gdb) x/i $rip
=> 0x7ff617231450 <Give.Give_Round>:    lea    eax,[rcx+0xf]
(gdb) stepi
(gdb) info registers
* rax 0x19               25                     r8  0x6a71c0           6975936              * rip    0x7ff617231453     <Give.Give_Round+3>
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x202              [ IF ]
  rcx 0xa                10                     r10 0x6cadb09eb66c     119493248333420        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rcx` holds 10 (in hex `0xa`). The result 25 (in hex `0x19`) goes into `eax`.
- **Registers:**  `rax` was `0x7ff617237270` and is now `0x19`. `rip` was `0x7ff617231450` and is now `0x7ff617231453`. The instruction is 3 bytes long (`8d 41 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 127, line 56: `and eax, ~15`

*round up to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x7ff617231453 <Give.Give_Round+3>:    and    eax,0xfffffff0
(gdb) stepi
(gdb) info registers
* rax 0x10               16                     r8  0x6a71c0           6975936              * rip    0x7ff617231456     <Give.Give_Round+6>
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x202              [ IF ]
  rcx 0xa                10                     r10 0x6cadb09eb66c     119493248333420        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0001 1001 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0001 0000 result = 16`
- **Registers:**  `rax` was `0x19` and is now `0x10`. `rip` was `0x7ff617231453` and is now `0x7ff617231456`. The instruction is 3 bytes long (`83 e0 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 127, line 57: `mov r10d, [Used]`

*load how much is used*

```text
(gdb) x/i $rip
=> 0x7ff617231456 <Give.Give_Round+6>:    mov    r10d,DWORD PTR [rip+0x1ba3]        # 0x7ff617233000 <__data_start__>
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x6a71c0           6975936              * rip    0x7ff61723145d     <Give.Give_Round+13>
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x202              [ IF ]
  rcx 0xa                10                   * r10 0x0                0                      cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff617233000`. That is the place that we call `Used`. It copies 4 bytes from the memory at `[Used]` into `r10d`. The number is `0`. Before, `r10d` held `0xb09eb66c`. That old number is gone now. The memory at `[Used]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x6cadb09eb66c` and is now `0x0`. `rip` was `0x7ff617231456` and is now `0x7ff61723145d`. The instruction is 7 bytes long (`44 8b 15 a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff617233000` (`Used`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 12 of 127, line 58: `add eax, r10d`

*add the new room*

```text
(gdb) x/i $rip
=> 0x7ff61723145d <Give.Give_Round+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x6a71c0           6975936              * rip    0x7ff617231460     <Give.Give_Round+16>
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x202              [ IF ]
  rcx 0xa                10                     r10 0x0                0                      cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `eax` held 16 (in hex `0x10`). `r10d` holds `0`. The processor calculates 16 + 0 = 16 and puts the result into `eax`.
- **Registers:**  `rip` was `0x7ff61723145d` and is now `0x7ff617231460`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 127, line 59: `cmp eax, SIZE`

*does it fit?*

```text
(gdb) x/i $rip
=> 0x7ff617231460 <Give.Give_Round+16>:    cmp    eax,0x100
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x6a71c0           6975936              * rip    0x7ff617231465     <Give.Give_Round+21>
  rbx 0xa                10                     r9  0x6a36d8           6960856              * eflags 0x283              [ CF SF IF ]
  rcx 0xa                10                     r10 0x0                0                      cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `cmp` compares `eax`, which holds 16 (in hex `0x10`), with the number 256 (in hex `0x100`). Secretly it subtracts: 16 − 256 = -240. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff617231460` and is now `0x7ff617231465`. The instruction is 5 bytes long (`3d 00 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 127, line 60: `ja .Give_Full`

*no, the block is full*

```text
(gdb) x/i $rip
=> 0x7ff617231465 <Give.Give_Round+21>:    ja     0x7ff617231478 <Give.Give_Full>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x6a71c0           6975936              * rip    0x7ff617231467     <Give.Give_Round+23>
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x283              [ CF SF IF ]
  rcx 0xa                10                     r10 0x0                0                      cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff617231465` and is now `0x7ff617231467`. The instruction is 2 bytes long (`77 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 127, line 61: `mov [Used], eax`

*keep the new end*

```text
(gdb) x/i $rip
=> 0x7ff617231467 <Give.Give_Round+23>:    mov    DWORD PTR [rip+0x1b93],eax        # 0x7ff617233000 <__data_start__>
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x6a71c0           6975936              * rip    0x7ff61723146d     <Give.Give_Round+29>
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x283              [ CF SF IF ]
  rcx 0xa                10                     r10 0x0                0                      cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff617233000`. That is the place that we call `Used`. It copies 4 bytes from `eax` into the memory at `[Used]`. The number is 16 (in hex `0x10`). Before, the memory at `[Used]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff617231467` and is now `0x7ff61723146d`. The instruction is 6 bytes long (`89 05 93 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff617233000` (`Used`) were `00 00 00 00` and are now `10 00 00 00`. The lowest byte stands first. As a number that is 16 (in hex `0x10`).

#### Step 16 of 127, line 62: `lea rax, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x7ff61723146d <Give.Give_Round+29>:    lea    rax,[rip+0x5bbc]        # 0x7ff617237030 <Block>
(gdb) stepi
(gdb) info registers
* rax 0x7ff617237030     140694926880816        r8  0x6a71c0           6975936              * rip    0x7ff617231474     <Give.Give_Round+36>
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x283              [ CF SF IF ]
  rcx 0xa                10                     r10 0x0                0                      cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff617237030` goes into `rax`.
- **Registers:**  `rax` was `0x10` and is now `0x7ff617237030`. `rip` was `0x7ff61723146d` and is now `0x7ff617231474`. The instruction is 7 bytes long (`48 8d 05 bc 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 127, line 63: `add rax, r10`

*the room begins at the old end*

```text
(gdb) x/i $rip
=> 0x7ff617231474 <Give.Give_Round+36>:    add    rax,r10
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x6a71c0           6975936              * rip    0x7ff617231477     <Give.Give_Round+39>
  rbx 0xa                10                     r9  0x6a36d8           6960856              * eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x0                0                      cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rax` held `0x7ff617237030`. `r10` holds `0`. The processor calculates 0x7ff617237030 + 0 = 0x7ff617237030 and puts the result into `rax`.
- **Registers:**  `rip` was `0x7ff617231474` and is now `0x7ff617231477`. The instruction is 3 bytes long (`4c 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 127, line 64: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff617231477 <Give.Give_Round+39>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x6a71c0           6975936              * rip    0x7ff617231489     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x0                0                      cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff617231489`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe18` and is now `0x5ffe20`. `rip` was `0x7ff617231477` and is now `0x7ff617231489`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe18`. There stood `89 14 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 19 of 127, line 84: `mov r12, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff617231489 <Show_Room.Show_Room_Push_Registers+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x6a71c0           6975936              * rip    0x7ff61723148c     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x0                0                      cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff617237030     140694926880816        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x7ff617237030`. Before, `r12` held `1`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0x7ff617237030`. `rip` was `0x7ff617231489` and is now `0x7ff61723148c`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 127, line 85: `mov r8d, -1`

*expect that there is none*

```text
(gdb) x/i $rip
=> 0x7ff61723148c <Show_Room.Show_Room_Push_Registers+17>:    mov    r8d,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816      * r8  0xffffffff         4294967295           * rip    0x7ff617231492     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x0                0                      cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237030     140694926880816        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It puts the number `0xffffffff` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x6a71c0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x6a71c0` and is now `0xffffffff`. `rip` was `0x7ff61723148c` and is now `0x7ff617231492`. The instruction is 6 bytes long (`41 b8 ff ff ff ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 127, line 86: `cmp r12, 0`

*is there one?*

```text
(gdb) x/i $rip
=> 0x7ff617231492 <Show_Room.Show_Room_Push_Registers+23>:    cmp    r12,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0xffffffff         4294967295           * rip    0x7ff617231496     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x0                0                      cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237030     140694926880816        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `cmp` compares `r12`, which holds `0x7ff617237030`, with the number `0`. Secretly it subtracts: 0x7ff617237030 − 0 = 0x7ff617237030. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff617231492` and is now `0x7ff617231496`. The instruction is 4 bytes long (`49 83 fc 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 127, line 87: `je .Show_Room_Show`

*no, show it*

```text
(gdb) x/i $rip
=> 0x7ff617231496 <Show_Room.Show_Room_Push_Registers+27>:    je     0x7ff6172314a5 <Show_Room.Show_Room_Show>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0xffffffff         4294967295           * rip    0x7ff617231498     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x0                0                      cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237030     140694926880816        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff617231496` and is now `0x7ff617231498`. The instruction is 2 bytes long (`74 0d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 127, line 88: `lea r10, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x7ff617231498 <Show_Room.Show_Room_Push_Registers+29>:    lea    r10,[rip+0x5b91]        # 0x7ff617237030 <Block>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0xffffffff         4294967295           * rip    0x7ff61723149f     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x206              [ PF IF ]
  rcx 0xa                10                   * r10 0x7ff617237030     140694926880816        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237030     140694926880816        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff617237030` goes into `r10`.
- **Registers:**  `r10` was `0x0` and is now `0x7ff617237030`. `rip` was `0x7ff617231498` and is now `0x7ff61723149f`. The instruction is 7 bytes long (`4c 8d 15 91 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 127, line 89: `sub rax, r10`

*how far is it from the start?*

```text
(gdb) x/i $rip
=> 0x7ff61723149f <Show_Room.Show_Room_Push_Registers+36>:    sub    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0xffffffff         4294967295           * rip    0x7ff6172314a2     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x6a36d8           6960856              * eflags 0x246              [ PF ZF IF ]
  rcx 0xa                10                     r10 0x7ff617237030     140694926880816        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237030     140694926880816        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rax` held `0x7ff617237030`. `r10` holds `0x7ff617237030`. The processor calculates 0x7ff617237030 − 0x7ff617237030 = 0 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff617237030` and is now `0x0`. `rip` was `0x7ff61723149f` and is now `0x7ff6172314a2`. The instruction is 3 bytes long (`4c 29 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 127, line 90: `mov r8d, eax`

*load the place*

```text
(gdb) x/i $rip
=> 0x7ff6172314a2 <Show_Room.Show_Room_Push_Registers+39>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x0                0                    * rip    0x7ff6172314a5     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x246              [ PF ZF IF ]
  rcx 0xa                10                     r10 0x7ff617237030     140694926880816        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237030     140694926880816        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `0`. Before, `r8d` held `0xffffffff` (with a sign that is -1). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xffffffff` and is now `0x0`. `rip` was `0x7ff6172314a2` and is now `0x7ff6172314a5`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 127, line 92: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6172314a5 <Show_Room.Show_Room_Show>:    lea    rcx,[rip+0x1b58]        # 0x7ff617233004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6172314ac     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff617233004     140694926864388        r10 0x7ff617237030     140694926880816        cs     0x33               51
  rdx 0x69ded0           6938320                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237030     140694926880816        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff617233004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0xa` and is now `0x7ff617233004`. `rip` was `0x7ff6172314a5` and is now `0x7ff6172314ac`. The instruction is 7 bytes long (`48 8d 0d 58 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 127, line 93: `mov edx, ebx`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff6172314ac <Show_Room.Show_Room_Show+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6172314ae     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x6a36d8           6960856                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff617233004     140694926864388        r10 0x7ff617237030     140694926880816        cs     0x33               51
* rdx 0xa                10                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237030     140694926880816        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 10 (in hex `0xa`). Before, `edx` held `0x69ded0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x69ded0` and is now `0xa`. `rip` was `0x7ff6172314ac` and is now `0x7ff6172314ae`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 127, line 94: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6172314ae <Show_Room.Show_Room_Show+9>:    call   0x7ff617232640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314b3     <Show_Room.Show_Roo…
  rbx 0xa                10                   * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237030     140694926880816        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rcx` was `0x7ff617233004` and is now `0x5ffd70`. `rdx` was `0xa` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x6a36d8` and is now `0x2042`. `r10` was `0x7ff617237030` and is now `0x5ffa3f`. `r11` was `0x5ffe88` and is now `0x5ffc70`. `rip` was `0x7ff6172314ae` and is now `0x7ff6172314b3`. The instruction is 5 bytes long (`e8 8d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 127, line 95: `mov rax, r12`

*load the address*

```text
(gdb) x/i $rip
=> 0x7ff6172314b3 <Show_Room.Show_Room_Show+14>:    mov    rax,r12
(gdb) stepi
(gdb) info registers
* rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314b6     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237030     140694926880816        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 8 bytes from `r12` into `rax`. The number is `0x7ff617237030`. Before, `rax` held 19 (in hex `0x13`). That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x13` and is now `0x7ff617237030`. `rip` was `0x7ff6172314b3` and is now `0x7ff6172314b6`. The instruction is 3 bytes long (`4c 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 127, line 97: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314b6 <Show_Room.Show_Room_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314ba     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237030     140694926880816        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff617237140
0x5ffe58:    0x00007ff6172314cc    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff6172314b6` and is now `0x7ff6172314ba`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 31 of 127, line 98: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314ba <Show_Room.Show_Room_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314bc     <Show_Room.Show_Roo…
  rbx 0xa                10                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff617237140    0x00007ff6172314cc
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x7ff617237030` and is now `0x1`. `rip` was `0x7ff6172314ba` and is now `0x7ff6172314bc`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 32 of 127, line 99: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314bc <Show_Room.Show_Room_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314bd     <Show_Room.Show_Roo…
* rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6172314cc    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
0x5ffe88:    0x00007ff6172310c9    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff617237140`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0xa` and is now `0x7ff617237140`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6172314bc` and is now `0x7ff6172314bd`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 71 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 33 of 127, line 100: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6172314bd <Show_Room.Show_Room_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314cc     <main+14>
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6172314cc`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6172314bd` and is now `0x7ff6172314cc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `cc 14 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 34 of 127, line 115: `mov ecx, 40`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff6172314cc <main+14>:    mov    ecx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314d1     <main+19>
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x28               40                     r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd70`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x28`. `rip` was `0x7ff6172314cc` and is now `0x7ff6172314d1`. The instruction is 5 bytes long (`b9 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 127, line 116: `call Show_Room`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff6172314d1 <main+19>:    call   0x7ff61723147b <Show_Room.Show_Room_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723147b     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6172314d6    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
0x5ffe88:    0x00007ff6172310c9    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6172314d6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6172314d1` and is now `0x7ff61723147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `d6 14 23 17 f6 7f 00 00`. As a number that is `0x7ff6172314d6`.

#### Step 36 of 127, line 79: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff61723147b <Show_Room.Show_Room_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723147c     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff617237140` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff61723147b` and is now `0x7ff61723147c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 71 23 17 f6 7f 00 00`. As a number that is `0x7ff617237140`.

#### Step 37 of 127, line 80: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff61723147c <Show_Room.Show_Room_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723147e     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff617237140
0x5ffe58:    0x00007ff6172314d6    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff61723147c` and is now `0x7ff61723147e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 38 of 127, line 81: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff61723147e <Show_Room.Show_Room_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231482     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff61723147e` and is now `0x7ff617231482`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 39 of 127, line 82: `mov ebx, ecx`

*keep the size*

```text
(gdb) x/i $rip
=> 0x7ff617231482 <Show_Room.Show_Room_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231484     <Show_Room.Show_Roo…
* rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 40 (in hex `0x28`). Before, `ebx` held `0x17237140`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff617237140` and is now `0x28`. `rip` was `0x7ff617231482` and is now `0x7ff617231484`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 127, line 83: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff617231484 <Show_Room.Show_Room_Push_Registers+9>:    call   0x7ff617231450 <Give.Give_Round>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231450     <Give.Give_Round>
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x000000000000000a    0x0000000000000000
0x5ffe38:    0x00000000006a36d8    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff617231489`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe18`. `rip` was `0x7ff617231484` and is now `0x7ff617231450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe18`, holds `89 14 23 17 f6 7f 00 00`. As a number that is `0x7ff617231489`.

#### Step 41 of 127, line 55: `lea eax, [rcx+15]`

*expect a rest*

```text
(gdb) x/i $rip
=> 0x7ff617231450 <Give.Give_Round>:    lea    eax,[rcx+0xf]
(gdb) stepi
(gdb) info registers
* rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231453     <Give.Give_Round+3>
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x000000000000000a    0x0000000000000000
0x5ffe38:    0x00000000006a36d8    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rcx` holds 40 (in hex `0x28`). The result 55 (in hex `0x37`) goes into `eax`.
- **Registers:**  `rax` was `0x7ff617237030` and is now `0x37`. `rip` was `0x7ff617231450` and is now `0x7ff617231453`. The instruction is 3 bytes long (`8d 41 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 127, line 56: `and eax, ~15`

*round up to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x7ff617231453 <Give.Give_Round+3>:    and    eax,0xfffffff0
(gdb) stepi
(gdb) info registers
* rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231456     <Give.Give_Round+6>
  rbx 0x28               40                     r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x000000000000000a    0x0000000000000000
0x5ffe38:    0x00000000006a36d8    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0011 0111 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0011 0000 result = 48`
- **Registers:**  `rax` was `0x37` and is now `0x30`. `rip` was `0x7ff617231453` and is now `0x7ff617231456`. The instruction is 3 bytes long (`83 e0 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 127, line 57: `mov r10d, [Used]`

*load how much is used*

```text
(gdb) x/i $rip
=> 0x7ff617231456 <Give.Give_Round+6>:    mov    r10d,DWORD PTR [rip+0x1ba3]        # 0x7ff617233000 <__data_start__>
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723145d     <Give.Give_Round+13>
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x28               40                   * r10 0x10               16                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x000000000000000a    0x0000000000000000
0x5ffe38:    0x00000000006a36d8    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff617233000`. That is the place that we call `Used`. It copies 4 bytes from the memory at `[Used]` into `r10d`. The number is 16 (in hex `0x10`). Before, `r10d` held `0x5ffa3f`. That old number is gone now. The memory at `[Used]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x5ffa3f` and is now `0x10`. `rip` was `0x7ff617231456` and is now `0x7ff61723145d`. The instruction is 7 bytes long (`44 8b 15 a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff617233000` (`Used`): `10 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 16 (in hex `0x10`).

#### Step 44 of 127, line 58: `add eax, r10d`

*add the new room*

```text
(gdb) x/i $rip
=> 0x7ff61723145d <Give.Give_Round+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x40               64                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231460     <Give.Give_Round+16>
  rbx 0x28               40                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x10               16                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x000000000000000a    0x0000000000000000
0x5ffe38:    0x00000000006a36d8    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `eax` held 48 (in hex `0x30`). `r10d` holds 16 (in hex `0x10`). The processor calculates 48 + 16 = 64 and puts the result into `eax`.
- **Registers:**  `rax` was `0x30` and is now `0x40`. `rip` was `0x7ff61723145d` and is now `0x7ff617231460`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 127, line 59: `cmp eax, SIZE`

*does it fit?*

```text
(gdb) x/i $rip
=> 0x7ff617231460 <Give.Give_Round+16>:    cmp    eax,0x100
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231465     <Give.Give_Round+21>
  rbx 0x28               40                     r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x28               40                     r10 0x10               16                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x000000000000000a    0x0000000000000000
0x5ffe38:    0x00000000006a36d8    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `cmp` compares `eax`, which holds 64 (in hex `0x40`), with the number 256 (in hex `0x100`). Secretly it subtracts: 64 − 256 = -192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff617231460` and is now `0x7ff617231465`. The instruction is 5 bytes long (`3d 00 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 127, line 60: `ja .Give_Full`

*no, the block is full*

```text
(gdb) x/i $rip
=> 0x7ff617231465 <Give.Give_Round+21>:    ja     0x7ff617231478 <Give.Give_Full>
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231467     <Give.Give_Round+23>
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x28               40                     r10 0x10               16                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x000000000000000a    0x0000000000000000
0x5ffe38:    0x00000000006a36d8    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff617231465` and is now `0x7ff617231467`. The instruction is 2 bytes long (`77 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 127, line 61: `mov [Used], eax`

*keep the new end*

```text
(gdb) x/i $rip
=> 0x7ff617231467 <Give.Give_Round+23>:    mov    DWORD PTR [rip+0x1b93],eax        # 0x7ff617233000 <__data_start__>
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x10    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723146d     <Give.Give_Round+29>
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x28               40                     r10 0x10               16                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x000000000000000a    0x0000000000000000
0x5ffe38:    0x00000000006a36d8    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff617233000`. That is the place that we call `Used`. It copies 4 bytes from `eax` into the memory at `[Used]`. The number is 64 (in hex `0x40`). Before, the memory at `[Used]` held 16 (in hex `0x10`). That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff617231467` and is now `0x7ff61723146d`. The instruction is 6 bytes long (`89 05 93 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff617233000` (`Used`) were `10 00 00 00` and are now `40 00 00 00`. The lowest byte stands first. As a number that is 64 (in hex `0x40`).

#### Step 48 of 127, line 62: `lea rax, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x7ff61723146d <Give.Give_Round+29>:    lea    rax,[rip+0x5bbc]        # 0x7ff617237030 <Block>
(gdb) stepi
(gdb) info registers
* rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231474     <Give.Give_Round+36>
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x28               40                     r10 0x10               16                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x000000000000000a    0x0000000000000000
0x5ffe38:    0x00000000006a36d8    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff617237030` goes into `rax`.
- **Registers:**  `rax` was `0x40` and is now `0x7ff617237030`. `rip` was `0x7ff61723146d` and is now `0x7ff617231474`. The instruction is 7 bytes long (`48 8d 05 bc 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 127, line 63: `add rax, r10`

*the room begins at the old end*

```text
(gdb) x/i $rip
=> 0x7ff617231474 <Give.Give_Round+36>:    add    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231477     <Give.Give_Round+39>
  rbx 0x28               40                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x10               16                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x000000000000000a    0x0000000000000000
0x5ffe38:    0x00000000006a36d8    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rax` held `0x7ff617237030`. `r10` holds 16 (in hex `0x10`). The processor calculates 0x7ff617237030 + 16 = 0x7ff617237040 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff617237030` and is now `0x7ff617237040`. `rip` was `0x7ff617231474` and is now `0x7ff617231477`. The instruction is 3 bytes long (`4c 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 127, line 64: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff617231477 <Give.Give_Round+39>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231489     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x10               16                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff617231489`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe18` and is now `0x5ffe20`. `rip` was `0x7ff617231477` and is now `0x7ff617231489`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe18`. There stood `89 14 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 51 of 127, line 84: `mov r12, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff617231489 <Show_Room.Show_Room_Push_Registers+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723148c     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x10               16                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff617237040     140694926880832        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x7ff617237040`. Before, `r12` held `1`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0x7ff617237040`. `rip` was `0x7ff617231489` and is now `0x7ff61723148c`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 127, line 85: `mov r8d, -1`

*expect that there is none*

```text
(gdb) x/i $rip
=> 0x7ff61723148c <Show_Room.Show_Room_Push_Registers+17>:    mov    r8d,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832      * r8  0xffffffff         4294967295           * rip    0x7ff617231492     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x10               16                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237040     140694926880832        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It puts the number `0xffffffff` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xffffffff`. `rip` was `0x7ff61723148c` and is now `0x7ff617231492`. The instruction is 6 bytes long (`41 b8 ff ff ff ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 127, line 86: `cmp r12, 0`

*is there one?*

```text
(gdb) x/i $rip
=> 0x7ff617231492 <Show_Room.Show_Room_Push_Registers+23>:    cmp    r12,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0xffffffff         4294967295           * rip    0x7ff617231496     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x10               16                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237040     140694926880832        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `cmp` compares `r12`, which holds `0x7ff617237040`, with the number `0`. Secretly it subtracts: 0x7ff617237040 − 0 = 0x7ff617237040. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff617231492` and is now `0x7ff617231496`. The instruction is 4 bytes long (`49 83 fc 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 127, line 87: `je .Show_Room_Show`

*no, show it*

```text
(gdb) x/i $rip
=> 0x7ff617231496 <Show_Room.Show_Room_Push_Registers+27>:    je     0x7ff6172314a5 <Show_Room.Show_Room_Show>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0xffffffff         4294967295           * rip    0x7ff617231498     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x10               16                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237040     140694926880832        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff617231496` and is now `0x7ff617231498`. The instruction is 2 bytes long (`74 0d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 127, line 88: `lea r10, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x7ff617231498 <Show_Room.Show_Room_Push_Registers+29>:    lea    r10,[rip+0x5b91]        # 0x7ff617237030 <Block>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0xffffffff         4294967295           * rip    0x7ff61723149f     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x28               40                   * r10 0x7ff617237030     140694926880816        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237040     140694926880832        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff617237030` goes into `r10`.
- **Registers:**  `r10` was `0x10` and is now `0x7ff617237030`. `rip` was `0x7ff617231498` and is now `0x7ff61723149f`. The instruction is 7 bytes long (`4c 8d 15 91 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 127, line 89: `sub rax, r10`

*how far is it from the start?*

```text
(gdb) x/i $rip
=> 0x7ff61723149f <Show_Room.Show_Room_Push_Registers+36>:    sub    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x10               16                     r8  0xffffffff         4294967295           * rip    0x7ff6172314a2     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x7ff617237030     140694926880816        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237040     140694926880832        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rax` held `0x7ff617237040`. `r10` holds `0x7ff617237030`. The processor calculates 0x7ff617237040 − 0x7ff617237030 = 16 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff617237040` and is now `0x10`. `rip` was `0x7ff61723149f` and is now `0x7ff6172314a2`. The instruction is 3 bytes long (`4c 29 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 127, line 90: `mov r8d, eax`

*load the place*

```text
(gdb) x/i $rip
=> 0x7ff6172314a2 <Show_Room.Show_Room_Push_Registers+39>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x10               16                   * r8  0x10               16                   * rip    0x7ff6172314a5     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x7ff617237030     140694926880816        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237040     140694926880832        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 16 (in hex `0x10`). Before, `r8d` held `0xffffffff` (with a sign that is -1). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xffffffff` and is now `0x10`. `rip` was `0x7ff6172314a2` and is now `0x7ff6172314a5`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 127, line 92: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6172314a5 <Show_Room.Show_Room_Show>:    lea    rcx,[rip+0x1b58]        # 0x7ff617233004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x10               16                   * rip    0x7ff6172314ac     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff617233004     140694926864388        r10 0x7ff617237030     140694926880816        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237040     140694926880832        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff617233004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x28` and is now `0x7ff617233004`. `rip` was `0x7ff6172314a5` and is now `0x7ff6172314ac`. The instruction is 7 bytes long (`48 8d 0d 58 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 127, line 93: `mov edx, ebx`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff6172314ac <Show_Room.Show_Room_Show+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x10               16                   * rip    0x7ff6172314ae     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff617233004     140694926864388        r10 0x7ff617237030     140694926880816        cs     0x33               51
* rdx 0x28               40                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237040     140694926880832        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x0000000000000000    0x00000000006a36d8
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 40 (in hex `0x28`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x28`. `rip` was `0x7ff6172314ac` and is now `0x7ff6172314ae`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 127, line 94: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6172314ae <Show_Room.Show_Room_Show+9>:    call   0x7ff617232640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314b3     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237040     140694926880832        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x10` and is now `0x14`. `rcx` was `0x7ff617233004` and is now `0x5ffd70`. `rdx` was `0x28` and is now `0x10000`. `r8` was `0x10` and is now `0x7ffffffffffffffc`. `r10` was `0x7ff617237030` and is now `0x5ffa3e`. `rip` was `0x7ff6172314ae` and is now `0x7ff6172314b3`. The instruction is 5 bytes long (`e8 8d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 127, line 95: `mov rax, r12`

*load the address*

```text
(gdb) x/i $rip
=> 0x7ff6172314b3 <Show_Room.Show_Room_Show+14>:    mov    rax,r12
(gdb) stepi
(gdb) info registers
* rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314b6     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237040     140694926880832        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 8 bytes from `r12` into `rax`. The number is `0x7ff617237040`. Before, `rax` held 20 (in hex `0x14`). That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x14` and is now `0x7ff617237040`. `rip` was `0x7ff6172314b3` and is now `0x7ff6172314b6`. The instruction is 3 bytes long (`4c 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 127, line 97: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314b6 <Show_Room.Show_Room_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314ba     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237040     140694926880832        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff617237140
0x5ffe58:    0x00007ff6172314d6    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff6172314b6` and is now `0x7ff6172314ba`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 63 of 127, line 98: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314ba <Show_Room.Show_Room_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314bc     <Show_Room.Show_Roo…
  rbx 0x28               40                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff617237140    0x00007ff6172314d6
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x7ff617237040` and is now `0x1`. `rip` was `0x7ff6172314ba` and is now `0x7ff6172314bc`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 64 of 127, line 99: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314bc <Show_Room.Show_Room_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314bd     <Show_Room.Show_Roo…
* rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6172314d6    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
0x5ffe88:    0x00007ff6172310c9    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff617237140`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x28` and is now `0x7ff617237140`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6172314bc` and is now `0x7ff6172314bd`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 71 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 65 of 127, line 100: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6172314bd <Show_Room.Show_Room_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314d6     <main+24>
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6172314d6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6172314bd` and is now `0x7ff6172314d6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `d6 14 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 66 of 127, line 117: `mov ecx, 100`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff6172314d6 <main+24>:    mov    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314db     <main+29>
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x64               100                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It puts the number 100 (in hex `0x64`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd70`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x64`. `rip` was `0x7ff6172314d6` and is now `0x7ff6172314db`. The instruction is 5 bytes long (`b9 64 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 127, line 118: `call Show_Room`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff6172314db <main+29>:    call   0x7ff61723147b <Show_Room.Show_Room_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723147b     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x64               100                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6172314e0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
0x5ffe88:    0x00007ff6172310c9    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6172314e0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6172314db` and is now `0x7ff61723147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `e0 14 23 17 f6 7f 00 00`. As a number that is `0x7ff6172314e0`.

#### Step 68 of 127, line 79: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff61723147b <Show_Room.Show_Room_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723147c     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x64               100                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff617237140` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff61723147b` and is now `0x7ff61723147c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 71 23 17 f6 7f 00 00`. As a number that is `0x7ff617237140`.

#### Step 69 of 127, line 80: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff61723147c <Show_Room.Show_Room_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723147e     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x64               100                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff617237140
0x5ffe58:    0x00007ff6172314e0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff61723147c` and is now `0x7ff61723147e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 70 of 127, line 81: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff61723147e <Show_Room.Show_Room_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231482     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff61723147e` and is now `0x7ff617231482`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 71 of 127, line 82: `mov ebx, ecx`

*keep the size*

```text
(gdb) x/i $rip
=> 0x7ff617231482 <Show_Room.Show_Room_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231484     <Show_Room.Show_Roo…
* rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 100 (in hex `0x64`). Before, `ebx` held `0x17237140`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff617237140` and is now `0x64`. `rip` was `0x7ff617231482` and is now `0x7ff617231484`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 127, line 83: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff617231484 <Show_Room.Show_Room_Push_Registers+9>:    call   0x7ff617231450 <Give.Give_Round>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237040     140694926880832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231450     <Give.Give_Round>
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000028    0x0000000000000010
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff617231489`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe18`. `rip` was `0x7ff617231484` and is now `0x7ff617231450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe18`, holds `89 14 23 17 f6 7f 00 00`. As a number that is `0x7ff617231489`.

#### Step 73 of 127, line 55: `lea eax, [rcx+15]`

*expect a rest*

```text
(gdb) x/i $rip
=> 0x7ff617231450 <Give.Give_Round>:    lea    eax,[rcx+0xf]
(gdb) stepi
(gdb) info registers
* rax 0x73               115                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231453     <Give.Give_Round+3>
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000028    0x0000000000000010
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rcx` holds 100 (in hex `0x64`). The result 115 (in hex `0x73`) goes into `eax`.
- **Registers:**  `rax` was `0x7ff617237040` and is now `0x73`. `rip` was `0x7ff617231450` and is now `0x7ff617231453`. The instruction is 3 bytes long (`8d 41 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 127, line 56: `and eax, ~15`

*round up to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x7ff617231453 <Give.Give_Round+3>:    and    eax,0xfffffff0
(gdb) stepi
(gdb) info registers
* rax 0x70               112                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231456     <Give.Give_Round+6>
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000028    0x0000000000000010
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0111 0011 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0111 0000 result = 112`
- **Registers:**  `rax` was `0x73` and is now `0x70`. `rip` was `0x7ff617231453` and is now `0x7ff617231456`. The instruction is 3 bytes long (`83 e0 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 127, line 57: `mov r10d, [Used]`

*load how much is used*

```text
(gdb) x/i $rip
=> 0x7ff617231456 <Give.Give_Round+6>:    mov    r10d,DWORD PTR [rip+0x1ba3]        # 0x7ff617233000 <__data_start__>
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x70               112                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723145d     <Give.Give_Round+13>
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                  * r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000028    0x0000000000000010
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff617233000`. That is the place that we call `Used`. It copies 4 bytes from the memory at `[Used]` into `r10d`. The number is 64 (in hex `0x40`). Before, `r10d` held `0x5ffa3e`. That old number is gone now. The memory at `[Used]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x5ffa3e` and is now `0x40`. `rip` was `0x7ff617231456` and is now `0x7ff61723145d`. The instruction is 7 bytes long (`44 8b 15 a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff617233000` (`Used`): `40 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 76 of 127, line 58: `add eax, r10d`

*add the new room*

```text
(gdb) x/i $rip
=> 0x7ff61723145d <Give.Give_Round+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0xb0               176                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231460     <Give.Give_Round+16>
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000028    0x0000000000000010
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `eax` held 112 (in hex `0x70`). `r10d` holds 64 (in hex `0x40`). The processor calculates 112 + 64 = 176 and puts the result into `eax`.
- **Registers:**  `rax` was `0x70` and is now `0xb0`. `rip` was `0x7ff61723145d` and is now `0x7ff617231460`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 127, line 59: `cmp eax, SIZE`

*does it fit?*

```text
(gdb) x/i $rip
=> 0x7ff617231460 <Give.Give_Round+16>:    cmp    eax,0x100
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231465     <Give.Give_Round+21>
  rbx 0x64               100                    r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x64               100                    r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000028    0x0000000000000010
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `cmp` compares `eax`, which holds 176 (in hex `0xb0`), with the number 256 (in hex `0x100`). Secretly it subtracts: 176 − 256 = -80. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff617231460` and is now `0x7ff617231465`. The instruction is 5 bytes long (`3d 00 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 127, line 60: `ja .Give_Full`

*no, the block is full*

```text
(gdb) x/i $rip
=> 0x7ff617231465 <Give.Give_Round+21>:    ja     0x7ff617231478 <Give.Give_Full>
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231467     <Give.Give_Round+23>
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x64               100                    r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000028    0x0000000000000010
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff617231465` and is now `0x7ff617231467`. The instruction is 2 bytes long (`77 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 127, line 61: `mov [Used], eax`

*keep the new end*

```text
(gdb) x/i $rip
=> 0x7ff617231467 <Give.Give_Round+23>:    mov    DWORD PTR [rip+0x1b93],eax        # 0x7ff617233000 <__data_start__>
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0x40    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723146d     <Give.Give_Round+29>
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x64               100                    r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000028    0x0000000000000010
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff617233000`. That is the place that we call `Used`. It copies 4 bytes from `eax` into the memory at `[Used]`. The number is 176 (in hex `0xb0`). Before, the memory at `[Used]` held 64 (in hex `0x40`). That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff617231467` and is now `0x7ff61723146d`. The instruction is 6 bytes long (`89 05 93 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff617233000` (`Used`) were `40 00 00 00` and are now `b0 00 00 00`. The lowest byte stands first. As a number that is 176 (in hex `0xb0`).

#### Step 80 of 127, line 62: `lea rax, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x7ff61723146d <Give.Give_Round+29>:    lea    rax,[rip+0x5bbc]        # 0x7ff617237030 <Block>
(gdb) stepi
(gdb) info registers
* rax 0x7ff617237030     140694926880816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231474     <Give.Give_Round+36>
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x64               100                    r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000028    0x0000000000000010
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff617237030` goes into `rax`.
- **Registers:**  `rax` was `0xb0` and is now `0x7ff617237030`. `rip` was `0x7ff61723146d` and is now `0x7ff617231474`. The instruction is 7 bytes long (`48 8d 05 bc 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 127, line 63: `add rax, r10`

*the room begins at the old end*

```text
(gdb) x/i $rip
=> 0x7ff617231474 <Give.Give_Round+36>:    add    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231477     <Give.Give_Round+39>
  rbx 0x64               100                    r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000028    0x0000000000000010
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rax` held `0x7ff617237030`. `r10` holds 64 (in hex `0x40`). The processor calculates 0x7ff617237030 + 64 = 0x7ff617237070 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff617237030` and is now `0x7ff617237070`. `rip` was `0x7ff617231474` and is now `0x7ff617231477`. The instruction is 3 bytes long (`4c 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 127, line 64: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff617231477 <Give.Give_Round+39>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231489     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff617231489`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe18` and is now `0x5ffe20`. `rip` was `0x7ff617231477` and is now `0x7ff617231489`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe18`. There stood `89 14 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 83 of 127, line 84: `mov r12, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff617231489 <Show_Room.Show_Room_Push_Registers+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723148c     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff617237070     140694926880880        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x7ff617237070`. Before, `r12` held `1`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0x7ff617237070`. `rip` was `0x7ff617231489` and is now `0x7ff61723148c`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 127, line 85: `mov r8d, -1`

*expect that there is none*

```text
(gdb) x/i $rip
=> 0x7ff61723148c <Show_Room.Show_Room_Push_Registers+17>:    mov    r8d,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880      * r8  0xffffffff         4294967295           * rip    0x7ff617231492     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237070     140694926880880        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It puts the number `0xffffffff` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xffffffff`. `rip` was `0x7ff61723148c` and is now `0x7ff617231492`. The instruction is 6 bytes long (`41 b8 ff ff ff ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 127, line 86: `cmp r12, 0`

*is there one?*

```text
(gdb) x/i $rip
=> 0x7ff617231492 <Show_Room.Show_Room_Push_Registers+23>:    cmp    r12,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0xffffffff         4294967295           * rip    0x7ff617231496     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237070     140694926880880        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `cmp` compares `r12`, which holds `0x7ff617237070`, with the number `0`. Secretly it subtracts: 0x7ff617237070 − 0 = 0x7ff617237070. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff617231492` and is now `0x7ff617231496`. The instruction is 4 bytes long (`49 83 fc 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 127, line 87: `je .Show_Room_Show`

*no, show it*

```text
(gdb) x/i $rip
=> 0x7ff617231496 <Show_Room.Show_Room_Push_Registers+27>:    je     0x7ff6172314a5 <Show_Room.Show_Room_Show>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0xffffffff         4294967295           * rip    0x7ff617231498     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237070     140694926880880        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff617231496` and is now `0x7ff617231498`. The instruction is 2 bytes long (`74 0d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 127, line 88: `lea r10, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x7ff617231498 <Show_Room.Show_Room_Push_Registers+29>:    lea    r10,[rip+0x5b91]        # 0x7ff617237030 <Block>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0xffffffff         4294967295           * rip    0x7ff61723149f     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                  * r10 0x7ff617237030     140694926880816        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237070     140694926880880        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff617237030` goes into `r10`.
- **Registers:**  `r10` was `0x40` and is now `0x7ff617237030`. `rip` was `0x7ff617231498` and is now `0x7ff61723149f`. The instruction is 7 bytes long (`4c 8d 15 91 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 127, line 89: `sub rax, r10`

*how far is it from the start?*

```text
(gdb) x/i $rip
=> 0x7ff61723149f <Show_Room.Show_Room_Push_Registers+36>:    sub    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x40               64                     r8  0xffffffff         4294967295           * rip    0x7ff6172314a2     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x7ff617237030     140694926880816        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237070     140694926880880        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rax` held `0x7ff617237070`. `r10` holds `0x7ff617237030`. The processor calculates 0x7ff617237070 − 0x7ff617237030 = 64 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff617237070` and is now `0x40`. `rip` was `0x7ff61723149f` and is now `0x7ff6172314a2`. The instruction is 3 bytes long (`4c 29 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 127, line 90: `mov r8d, eax`

*load the place*

```text
(gdb) x/i $rip
=> 0x7ff6172314a2 <Show_Room.Show_Room_Push_Registers+39>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x40               64                   * r8  0x40               64                   * rip    0x7ff6172314a5     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0x7ff617237030     140694926880816        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237070     140694926880880        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 64 (in hex `0x40`). Before, `r8d` held `0xffffffff` (with a sign that is -1). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xffffffff` and is now `0x40`. `rip` was `0x7ff6172314a2` and is now `0x7ff6172314a5`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 127, line 92: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6172314a5 <Show_Room.Show_Room_Show>:    lea    rcx,[rip+0x1b58]        # 0x7ff617233004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r8  0x40               64                   * rip    0x7ff6172314ac     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff617233004     140694926864388        r10 0x7ff617237030     140694926880816        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237070     140694926880880        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff617233004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x64` and is now `0x7ff617233004`. `rip` was `0x7ff6172314a5` and is now `0x7ff6172314ac`. The instruction is 7 bytes long (`48 8d 0d 58 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 127, line 93: `mov edx, ebx`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff6172314ac <Show_Room.Show_Room_Show+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r8  0x40               64                   * rip    0x7ff6172314ae     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff617233004     140694926864388        r10 0x7ff617237030     140694926880816        cs     0x33               51
* rdx 0x64               100                    r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237070     140694926880880        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000028
0x5ffe30:    0x0000000000000010    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 100 (in hex `0x64`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x64`. `rip` was `0x7ff6172314ac` and is now `0x7ff6172314ae`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 127, line 94: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6172314ae <Show_Room.Show_Room_Show+9>:    call   0x7ff617232640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314b3     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237070     140694926880880        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000064
0x5ffe30:    0x0000000000000040    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x40` and is now `0x14`. `rcx` was `0x7ff617233004` and is now `0x5ffd70`. `rdx` was `0x64` and is now `0x10000`. `r8` was `0x40` and is now `0x7ffffffffffffffc`. `r10` was `0x7ff617237030` and is now `0x5ffa3e`. `rip` was `0x7ff6172314ae` and is now `0x7ff6172314b3`. The instruction is 5 bytes long (`e8 8d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 93 of 127, line 95: `mov rax, r12`

*load the address*

```text
(gdb) x/i $rip
=> 0x7ff6172314b3 <Show_Room.Show_Room_Show+14>:    mov    rax,r12
(gdb) stepi
(gdb) info registers
* rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314b6     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237070     140694926880880        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000064
0x5ffe30:    0x0000000000000040    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 8 bytes from `r12` into `rax`. The number is `0x7ff617237070`. Before, `rax` held 20 (in hex `0x14`). That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x14` and is now `0x7ff617237070`. `rip` was `0x7ff6172314b3` and is now `0x7ff6172314b6`. The instruction is 3 bytes long (`4c 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 127, line 97: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314b6 <Show_Room.Show_Room_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314ba     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff617237070     140694926880880        ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff617237140
0x5ffe58:    0x00007ff6172314e0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff6172314b6` and is now `0x7ff6172314ba`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 95 of 127, line 98: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314ba <Show_Room.Show_Room_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314bc     <Show_Room.Show_Roo…
  rbx 0x64               100                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff617237140    0x00007ff6172314e0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x7ff617237070` and is now `0x1`. `rip` was `0x7ff6172314ba` and is now `0x7ff6172314bc`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 96 of 127, line 99: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314bc <Show_Room.Show_Room_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314bd     <Show_Room.Show_Roo…
* rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6172314e0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
0x5ffe88:    0x00007ff6172310c9    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff617237140`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x64` and is now `0x7ff617237140`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6172314bc` and is now `0x7ff6172314bd`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 71 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 97 of 127, line 100: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6172314bd <Show_Room.Show_Room_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314e0     <main+34>
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6172314e0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6172314bd` and is now `0x7ff6172314e0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `e0 14 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 98 of 127, line 119: `mov ecx, 200`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff6172314e0 <main+34>:    mov    ecx,0xc8
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314e5     <main+39>
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0xc8               200                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It puts the number 200 (in hex `0xc8`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd70`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0xc8`. `rip` was `0x7ff6172314e0` and is now `0x7ff6172314e5`. The instruction is 5 bytes long (`b9 c8 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 127, line 120: `call Show_Room`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff6172314e5 <main+39>:    call   0x7ff61723147b <Show_Room.Show_Room_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723147b     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0xc8               200                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6172314ea    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
0x5ffe88:    0x00007ff6172310c9    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6172314ea`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6172314e5` and is now `0x7ff61723147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `ea 14 23 17 f6 7f 00 00`. As a number that is `0x7ff6172314ea`.

#### Step 100 of 127, line 79: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff61723147b <Show_Room.Show_Room_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723147c     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0xc8               200                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff617237140` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff61723147b` and is now `0x7ff61723147c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 71 23 17 f6 7f 00 00`. As a number that is `0x7ff617237140`.

#### Step 101 of 127, line 80: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff61723147c <Show_Room.Show_Room_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723147e     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0xc8               200                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff617237140
0x5ffe58:    0x00007ff6172314ea    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff61723147c` and is now `0x7ff61723147e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 102 of 127, line 81: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff61723147e <Show_Room.Show_Room_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231482     <Show_Room.Show_Roo…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0xc8               200                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000064
0x5ffe30:    0x0000000000000040    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff61723147e` and is now `0x7ff617231482`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 103 of 127, line 82: `mov ebx, ecx`

*keep the size*

```text
(gdb) x/i $rip
=> 0x7ff617231482 <Show_Room.Show_Room_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231484     <Show_Room.Show_Roo…
* rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0xc8               200                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000064
0x5ffe30:    0x0000000000000040    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 200 (in hex `0xc8`). Before, `ebx` held `0x17237140`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff617237140` and is now `0xc8`. `rip` was `0x7ff617231482` and is now `0x7ff617231484`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 127, line 83: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff617231484 <Show_Room.Show_Room_Push_Registers+9>:    call   0x7ff617231450 <Give.Give_Round>
(gdb) stepi
(gdb) info registers
  rax 0x7ff617237070     140694926880880        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231450     <Give.Give_Round>
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0xc8               200                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000064    0x0000000000000040
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff617231489`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe18`. `rip` was `0x7ff617231484` and is now `0x7ff617231450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe18`, holds `89 14 23 17 f6 7f 00 00`. As a number that is `0x7ff617231489`.

#### Step 105 of 127, line 55: `lea eax, [rcx+15]`

*expect a rest*

```text
(gdb) x/i $rip
=> 0x7ff617231450 <Give.Give_Round>:    lea    eax,[rcx+0xf]
(gdb) stepi
(gdb) info registers
* rax 0xd7               215                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231453     <Give.Give_Round+3>
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0xc8               200                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000064    0x0000000000000040
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rcx` holds 200 (in hex `0xc8`). The result 215 (in hex `0xd7`) goes into `eax`.
- **Registers:**  `rax` was `0x7ff617237070` and is now `0xd7`. `rip` was `0x7ff617231450` and is now `0x7ff617231453`. The instruction is 3 bytes long (`8d 41 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 127, line 56: `and eax, ~15`

*round up to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x7ff617231453 <Give.Give_Round+3>:    and    eax,0xfffffff0
(gdb) stepi
(gdb) info registers
* rax 0xd0               208                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231456     <Give.Give_Round+6>
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0xc8               200                    r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000064    0x0000000000000040
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 1101 0111 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 1101 0000 result = 208`
- **Registers:**  `rax` was `0xd7` and is now `0xd0`. `rip` was `0x7ff617231453` and is now `0x7ff617231456`. The instruction is 3 bytes long (`83 e0 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 127, line 57: `mov r10d, [Used]`

*load how much is used*

```text
(gdb) x/i $rip
=> 0x7ff617231456 <Give.Give_Round+6>:    mov    r10d,DWORD PTR [rip+0x1ba3]        # 0x7ff617233000 <__data_start__>
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd0               208                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723145d     <Give.Give_Round+13>
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0xc8               200                  * r10 0xb0               176                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000064    0x0000000000000040
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/4xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff617233000`. That is the place that we call `Used`. It copies 4 bytes from the memory at `[Used]` into `r10d`. The number is 176 (in hex `0xb0`). Before, `r10d` held `0x5ffa3e`. That old number is gone now. The memory at `[Used]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x5ffa3e` and is now `0xb0`. `rip` was `0x7ff617231456` and is now `0x7ff61723145d`. The instruction is 7 bytes long (`44 8b 15 a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff617233000` (`Used`): `b0 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 176 (in hex `0xb0`).

#### Step 108 of 127, line 58: `add eax, r10d`

*add the new room*

```text
(gdb) x/i $rip
=> 0x7ff61723145d <Give.Give_Round+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x180              384                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231460     <Give.Give_Round+16>
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0xc8               200                    r10 0xb0               176                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000064    0x0000000000000040
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `eax` held 208 (in hex `0xd0`). `r10d` holds 176 (in hex `0xb0`). The processor calculates 208 + 176 = 384 and puts the result into `eax`.
- **Registers:**  `rax` was `0xd0` and is now `0x180`. `rip` was `0x7ff61723145d` and is now `0x7ff617231460`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 127, line 59: `cmp eax, SIZE`

*does it fit?*

```text
(gdb) x/i $rip
=> 0x7ff617231460 <Give.Give_Round+16>:    cmp    eax,0x100
(gdb) stepi
(gdb) info registers
  rax 0x180              384                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231465     <Give.Give_Round+21>
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0xc8               200                    r10 0xb0               176                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000064    0x0000000000000040
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `cmp` compares `eax`, which holds 384 (in hex `0x180`), with the number 256 (in hex `0x100`). Secretly it subtracts: 384 − 256 = 128. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff617231460` and is now `0x7ff617231465`. The instruction is 5 bytes long (`3d 00 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 127, line 60: `ja .Give_Full`

*no, the block is full*

```text
(gdb) x/i $rip
=> 0x7ff617231465 <Give.Give_Round+21>:    ja     0x7ff617231478 <Give.Give_Full>
(gdb) stepi
(gdb) info registers
  rax 0x180              384                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231478     <Give.Give_Full>
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0xc8               200                    r10 0xb0               176                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000064    0x0000000000000040
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 0, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Give_Full`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff617231465` and is now `0x7ff617231478`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 127, line 66: `xor eax, eax`

*there is no room*

```text
(gdb) x/i $rip
=> 0x7ff617231478 <Give.Give_Full>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723147a     <Give.Give_Full+2>
  rbx 0xc8               200                    r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0xc8               200                    r10 0xb0               176                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe18           0x5ffe18               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff617231489    0x00000000005ffe90
0x5ffe28:    0x0000000000000064    0x0000000000000040
0x5ffe38:    0x0000000000002042    0x000000000000003d
0x5ffe48:    0x0000000000000001    0x00007ff617237140
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 384 (in hex `0x180`).
- **Registers:**  `rax` was `0x180` and is now `0x0`. `rip` was `0x7ff617231478` and is now `0x7ff61723147a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 127, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff61723147a <Give.Give_Full+2>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff617231489     <Show_Room.Show_Roo…
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0xc8               200                    r10 0xb0               176                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000064
0x5ffe30:    0x0000000000000040    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff617231489`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe18` and is now `0x5ffe20`. `rip` was `0x7ff61723147a` and is now `0x7ff617231489`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe18`. There stood `89 14 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 113 of 127, line 84: `mov r12, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff617231489 <Show_Room.Show_Room_Push_Registers+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61723148c     <Show_Room.Show_Roo…
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0xc8               200                    r10 0xb0               176                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000064
0x5ffe30:    0x0000000000000040    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0`. Before, `r12` held `1`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff617231489` and is now `0x7ff61723148c`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 127, line 85: `mov r8d, -1`

*expect that there is none*

```text
(gdb) x/i $rip
=> 0x7ff61723148c <Show_Room.Show_Room_Push_Registers+17>:    mov    r8d,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0xffffffff         4294967295           * rip    0x7ff617231492     <Show_Room.Show_Roo…
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0xc8               200                    r10 0xb0               176                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000064
0x5ffe30:    0x0000000000000040    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It puts the number `0xffffffff` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xffffffff`. `rip` was `0x7ff61723148c` and is now `0x7ff617231492`. The instruction is 6 bytes long (`41 b8 ff ff ff ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 127, line 86: `cmp r12, 0`

*is there one?*

```text
(gdb) x/i $rip
=> 0x7ff617231492 <Show_Room.Show_Room_Push_Registers+23>:    cmp    r12,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xffffffff         4294967295           * rip    0x7ff617231496     <Show_Room.Show_Roo…
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0xc8               200                    r10 0xb0               176                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000064
0x5ffe30:    0x0000000000000040    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `cmp` compares `r12`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff617231492` and is now `0x7ff617231496`. The instruction is 4 bytes long (`49 83 fc 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 127, line 87: `je .Show_Room_Show`

*no, show it*

```text
(gdb) x/i $rip
=> 0x7ff617231496 <Show_Room.Show_Room_Push_Registers+27>:    je     0x7ff6172314a5 <Show_Room.Show_Room_Show>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xffffffff         4294967295           * rip    0x7ff6172314a5     <Show_Room.Show_Roo…
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0xc8               200                    r10 0xb0               176                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000064
0x5ffe30:    0x0000000000000040    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Room_Show`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff617231496` and is now `0x7ff6172314a5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 127, line 92: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6172314a5 <Show_Room.Show_Room_Show>:    lea    rcx,[rip+0x1b58]        # 0x7ff617233004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xffffffff         4294967295           * rip    0x7ff6172314ac     <Show_Room.Show_Roo…
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff617233004     140694926864388        r10 0xb0               176                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000064
0x5ffe30:    0x0000000000000040    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff617233004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0xc8` and is now `0x7ff617233004`. `rip` was `0x7ff6172314a5` and is now `0x7ff6172314ac`. The instruction is 7 bytes long (`48 8d 0d 58 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 127, line 93: `mov edx, ebx`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff6172314ac <Show_Room.Show_Room_Show+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xffffffff         4294967295           * rip    0x7ff6172314ae     <Show_Room.Show_Roo…
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff617233004     140694926864388        r10 0xb0               176                    cs     0x33               51
* rdx 0xc8               200                    r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000064
0x5ffe30:    0x0000000000000040    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 200 (in hex `0xc8`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xc8`. `rip` was `0x7ff6172314ac` and is now `0x7ff6172314ae`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 127, line 94: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6172314ae <Show_Room.Show_Room_Show+9>:    call   0x7ff617232640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314b3     <Show_Room.Show_Roo…
  rbx 0xc8               200                    r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000000000c8
0x5ffe30:    0x00000000ffffffff    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rcx` was `0x7ff617233004` and is now `0x5ffd70`. `rdx` was `0xc8` and is now `0x10000`. `r8` was `0xffffffff` and is now `0x7ffffffffffffffc`. `r10` was `0xb0` and is now `0x5ffa3f`. `rip` was `0x7ff6172314ae` and is now `0x7ff6172314b3`. The instruction is 5 bytes long (`e8 8d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 120 of 127, line 95: `mov rax, r12`

*load the address*

```text
(gdb) x/i $rip
=> 0x7ff6172314b3 <Show_Room.Show_Room_Show+14>:    mov    rax,r12
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314b6     <Show_Room.Show_Roo…
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000000000c8
0x5ffe30:    0x00000000ffffffff    0x0000000000002042
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It copies 8 bytes from `r12` into `rax`. The number is `0`. Before, `rax` held 20 (in hex `0x14`). That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x7ff6172314b3` and is now `0x7ff6172314b6`. The instruction is 3 bytes long (`4c 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 127, line 97: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314b6 <Show_Room.Show_Room_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314ba     <Show_Room.Show_Roo…
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff617237140
0x5ffe58:    0x00007ff6172314ea    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff6172314b6` and is now `0x7ff6172314ba`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 122 of 127, line 98: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314ba <Show_Room.Show_Room_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314bc     <Show_Room.Show_Roo…
  rbx 0xc8               200                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff617237140    0x00007ff6172314ea
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff6172314ba` and is now `0x7ff6172314bc`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 123 of 127, line 99: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314bc <Show_Room.Show_Room_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314bd     <Show_Room.Show_Roo…
* rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6172314ea    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff617237140    0x0000000000000001
0x5ffe88:    0x00007ff6172310c9    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff617237140`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0xc8` and is now `0x7ff617237140`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6172314bc` and is now `0x7ff6172314bd`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 71 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 124 of 127, line 100: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6172314bd <Show_Room.Show_Room_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314ea     <main.main_Pop_Regi…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6172314ea`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6172314bd` and is now `0x7ff6172314ea`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `ea 14 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 125 of 127, line 122: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6172314ea <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314ec     <main.main_Pop_Regi…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff617237140
0x5ffe80:    0x0000000000000001    0x00007ff6172310c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6172314ea` and is now `0x7ff6172314ec`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 127, line 123: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6172314ec <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172314f0     <main.main_Pop_Regi…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6172310c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff617231500    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff6172314ec` and is now `0x7ff6172314f0`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 127 of 127, line 124: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6172314f0 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6172310c9     <__tmainCRTStartup+…
  rbx 0x7ff617237140     140694926881088        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x69ded0           6938320                es     0x2b               43
  rbp 0x7ff617237148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x69de50           6938192                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff617231500
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/25xb 0x7ff617233000
0x7ff617233000 <__data_start__>:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x7ff617233008 <Text+4>:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x7ff617233010 <Text+12>:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x7ff617233018 <Text+20>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6172310c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6172314f0` and is now `0x7ff6172310c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 23 17 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `pieces.asm`: the source code

```nasm
;
; FILE: pieces.asm
;
; DESCRIPTION:
; A heap that can use its rooms again.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

SIZE                          equ 256                           ; bytes of the big block
SMALLEST                      equ 32                            ; smallest piece worth a cut

struc Piece                                                     ; header in front of every room
.size:
  resq      1                                                   ; bytes, together with the header
.free:
  resq      1                                                   ; 1 if nobody uses it
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "[%d%c] ", 0                                        ; one piece

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Block:
  resb      SIZE                                                ; the big block

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes one free piece out of the whole block.
;
; @details It must run before the first room is given.
;
; @param   None
; @retval  None
;
Start_Heap:
.Start_Heap_Write:
  lea       rax, [Block]                                        ; load address of the block
  mov       qword [rax+Piece.size], SIZE                        ; it has all bytes
  mov       qword [rax+Piece.free], 1                           ; nobody uses it
  ret                                                           ; return to caller

;
; @brief   Searches the first free piece that is large enough.
;
; @details A piece that is much too large is cut in two.
;
; @param   ecx  how many bytes
; @retval  rax  address of the room, or 0 if there is none
;
Give:
.Give_Start:
  lea       r10d, [rcx+Piece_size+15]                           ; add the header and a rest
  and       r10d, ~15                                           ; round to a multiple of 16
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Give_Look:
  cmp       qword [rax+Piece.free], 0                           ; does somebody use it?
  je        .Give_Next                                          ; yes, go on
  cmp       [rax+Piece.size], r10                               ; is it large enough?
  jae       .Give_Found                                         ; yes, take it
.Give_Next:
  add       rax, [rax+Piece.size]                               ; go to the next piece
  cmp       rax, r11                                            ; is this the end?
  jb        .Give_Look                                          ; no, look at it
  xor       eax, eax                                            ; there is no room
  ret                                                           ; return to caller
.Give_Found:
  mov       r11, [rax+Piece.size]                               ; load its size
  sub       r11, r10                                            ; how much is left over?
  cmp       r11, SMALLEST                                       ; is it worth a cut?
  jb        .Give_Take                                          ; no, take all of it
  mov       [rax+Piece.size], r10                               ; the first part is the room
  mov       [rax+r10+Piece.size], r11                           ; the second part is a new piece
  mov       qword [rax+r10+Piece.free], 1                       ; nobody uses it
.Give_Take:
  mov       qword [rax+Piece.free], 0                           ; the piece is used now
  add       rax, Piece_size                                     ; the room begins behind the header
  ret                                                           ; return to caller

;
; @brief   Makes a piece free and glues free neighbors together.
;
; @details It walks through the block once.
;
; @param   rcx  address of the room
; @retval  None
;
Take_Back:
.Take_Back_Free:
  mov       qword [rcx-Piece_size+Piece.free], 1                ; nobody uses it any more
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Take_Back_Look:
  mov       r10, rax                                            ; copy the address
  add       r10, [rax+Piece.size]                               ; here begins the next piece
  cmp       r10, r11                                            ; is there none?
  jae       .Take_Back_Done                                     ; then stop
  cmp       qword [rax+Piece.free], 0                           ; is the first one used?
  je        .Take_Back_Next                                     ; yes, go on
  cmp       qword [r10+Piece.free], 0                           ; is the second one used?
  je        .Take_Back_Next                                     ; yes, go on
  mov       r10, [r10+Piece.size]                               ; load the size of the second one
  add       [rax+Piece.size], r10                               ; the first one takes it
  jmp       .Take_Back_Look                                     ; look at the same piece again
.Take_Back_Next:
  mov       rax, r10                                            ; go to the next piece
  jmp       .Take_Back_Look                                     ; look at it
.Take_Back_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the size of all pieces and who is free.
;
; @details It walks from header to header.
;
; @param   None
; @retval  None
;
Show_Pieces:
.Show_Pieces_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Block]                                        ; begin with the first piece
.Show_Pieces_Next:
  mov       rdx, [rbx+Piece.size]                               ; load the size
  mov       eax, '-'                                            ; expect a free piece
  mov       r10d, '#'                                           ; and this for a used one
  cmp       qword [rbx+Piece.free], 0                           ; is it used?
  cmove     eax, r10d                                           ; yes, take the other letter
  lea       rcx, [Form]                                         ; load address of the line
  mov       r8d, eax                                            ; load the letter
  call      printf                                              ; show it
  add       rbx, [rbx+Piece.size]                               ; go to the next piece
  lea       rax, [Block+SIZE]                                   ; load address behind the block
  cmp       rbx, rax                                            ; compare both
  jb        .Show_Pieces_Next                                   ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Pieces_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks for rooms and gives them back.
;
; @details # is used, - is free. The numbers are the sizes with the header.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      Start_Heap                                          ; begin with one free piece
  call      Show_Pieces                                         ; show it
  mov       ecx, 40                                             ; load the size
  call      Give                                                ; ask for a room
  mov       rbx, rax                                            ; keep room 0
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 20                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r12, rax                                            ; keep room 1
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 60                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r13, rax                                            ; keep room 2
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, rbx                                            ; load address of room 0
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 10                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r14, rax                                            ; keep room 3
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, r12                                            ; load address of room 1
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, r13                                            ; load address of room 2
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                   | **What it does**                                             |
| -------- | ------------------------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`                              | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                            | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern putchar`                           | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                              | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `SIZE equ 256`                             | It gives a number a name: `SIZE` means `256` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `SMALLEST equ 32`                          | It gives a number a name: `SMALLEST` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `struc Piece`                              | It begins the plan of a thing with several fields, called `Piece`. It makes no bytes. NASM only counts the distances of the fields. |
| 23       | `.size:`                                   | A name for this place inside the data.                       |
| 24       | `resq 1`                                   | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 25       | `.free:`                                   | A name for this place inside the data.                       |
| 26       | `resq 1`                                   | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 27       | `endstruc`                                 | The plan ends here. NASM now also knows `Piece_size`, the number of bytes of one whole thing. |
| 33       | `section .data`                            | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `Form:`                                    | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 35       | `db "[%d%c] ", 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 41       | `section .bss`                             | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 42       | `alignb 16`                                | It leaves bytes empty until the address is divisible by 16.  |
| 43       | `Block:`                                   | A name for the memory that follows. In the code, `Block` is the address of its first byte, and `[Block]` is what lies there. |
| 44       | `resb SIZE`                                | It reserves room in memory: `SIZE` times 1 byte. It is 0 when the program starts. |
| 50       | `section .text`                            | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `Start_Heap:`                              | The function `Start_Heap` begins here. What it does: Makes one free piece out of the whole block. |
| 61       | `.Start_Heap_Write:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Heap_Write`. |
| 62       | `lea rax, [Block]`                         | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `mov qword [rax+Piece.size], SIZE`         | It copies the number `SIZE` (that is 256) into the memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes). The old number there is gone. No flag changes. |
| 64       | `mov qword [rax+Piece.free], 1`            | It copies the number 1 into the memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 65       | `ret`                                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 75       | `Give:`                                    | The function `Give` begins here. What it does: Searches the first free piece that is large enough. |
| 76       | `.Give_Start:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Start`. |
| 77       | `lea r10d, [rcx+Piece_size+15]`            | It works out the address in `rcx` plus the address of `Piece_size` plus 15 and puts this address into `r10d`. It only calculates: it does not read the memory. No flag changes. |
| 78       | `and r10d, ~15`                            | It keeps the bits of `r10d` where the number `~15` also has a 1, and sets all others to 0. Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 79       | `lea rax, [Block]`                         | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `lea r11, [Block+SIZE]`                    | It works out the address of `Block` plus `SIZE` (that is 256) and puts this address into `r11`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `.Give_Look:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Look`. |
| 82       | `cmp qword [rax+Piece.free], 0`            | It compares the number in memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 83       | `je .Give_Next`                            | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Give_Next`. If no, it simply goes on with the next line. |
| 84       | `cmp [rax+Piece.size], r10`                | It compares the number in memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes) with the number in `r10`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 85       | `jae .Give_Found`                          | It asks: was the first number above or equal, without a sign? The flags know it: yes means CF is 0. If yes, the program goes on at `.Give_Found`. If no, it simply goes on with the next line. |
| 86       | `.Give_Next:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Next`. |
| 87       | `add rax, [rax+Piece.size]`                | It adds the number in memory at the address in `rax` plus the distance of the field `Piece.size` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 88       | `cmp rax, r11`                             | It compares the number in `rax` (8 bytes) with the number in `r11`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 89       | `jb .Give_Look`                            | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Give_Look`. If no, it simply goes on with the next line. |
| 90       | `xor eax, eax`                             | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 91       | `ret`                                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 92       | `.Give_Found:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Found`. |
| 93       | `mov r11, [rax+Piece.size]`                | It goes to the memory at the address in `rax` plus the distance of the field `Piece.size`, reads 8 bytes and copies them into `r11`. The memory keeps its number. The old number in `r11` is gone. No flag changes. |
| 94       | `sub r11, r10`                             | It subtracts the number in `r10` from `r11` (8 bytes). The difference stays in `r11`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 95       | `cmp r11, SMALLEST`                        | It compares the number in `r11` (8 bytes) with the number `SMALLEST` (that is 32). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 96       | `jb .Give_Take`                            | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Give_Take`. If no, it simply goes on with the next line. |
| 97       | `mov [rax+Piece.size], r10`                | It copies the number in `r10` into the memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes). The old number there is gone. No flag changes. |
| 98       | `mov [rax+r10+Piece.size], r11`            | It copies the number in `r11` into the memory at the address in `rax` plus `r10` plus the distance of the field `Piece.size` (8 bytes). The old number there is gone. No flag changes. |
| 99       | `mov qword [rax+r10+Piece.free], 1`        | It copies the number 1 into the memory at the address in `rax` plus `r10` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 100      | `.Give_Take:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Take`. |
| 101      | `mov qword [rax+Piece.free], 0`            | It copies the number 0 into the memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 102      | `add rax, Piece_size`                      | It adds the number `Piece_size` (the bytes of one whole `Piece`) to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 103      | `ret`                                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 113      | `Take_Back:`                               | The function `Take_Back` begins here. What it does: Makes a piece free and glues free neighbors together. |
| 114      | `.Take_Back_Free:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Free`. |
| 115      | `mov qword [rcx-Piece_size+Piece.free], 1` | It copies the number 1 into the memory at the address in `rcx` minus the address of `Piece_size` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 116      | `lea rax, [Block]`                         | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 117      | `lea r11, [Block+SIZE]`                    | It works out the address of `Block` plus `SIZE` (that is 256) and puts this address into `r11`. It only calculates: it does not read the memory. No flag changes. |
| 118      | `.Take_Back_Look:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Look`. |
| 119      | `mov r10, rax`                             | It copies the number in `rax` into `r10`. `rax` keeps its number, the old number in `r10` is gone. No flag changes. |
| 120      | `add r10, [rax+Piece.size]`                | It adds the number in memory at the address in `rax` plus the distance of the field `Piece.size` to `r10` (8 bytes). The sum stays in `r10`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 121      | `cmp r10, r11`                             | It compares the number in `r10` (8 bytes) with the number in `r11`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 122      | `jae .Take_Back_Done`                      | It asks: was the first number above or equal, without a sign? The flags know it: yes means CF is 0. If yes, the program goes on at `.Take_Back_Done`. If no, it simply goes on with the next line. |
| 123      | `cmp qword [rax+Piece.free], 0`            | It compares the number in memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 124      | `je .Take_Back_Next`                       | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Take_Back_Next`. If no, it simply goes on with the next line. |
| 125      | `cmp qword [r10+Piece.free], 0`            | It compares the number in memory at the address in `r10` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 126      | `je .Take_Back_Next`                       | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Take_Back_Next`. If no, it simply goes on with the next line. |
| 127      | `mov r10, [r10+Piece.size]`                | It goes to the memory at the address in `r10` plus the distance of the field `Piece.size`, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 128      | `add [rax+Piece.size], r10`                | It adds the number in `r10` to the memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 129      | `jmp .Take_Back_Look`                      | It jumps to `.Take_Back_Look`, always, without a question. The program goes on there. No flag changes. |
| 130      | `.Take_Back_Next:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Next`. |
| 131      | `mov rax, r10`                             | It copies the number in `r10` into `rax`. `r10` keeps its number, the old number in `rax` is gone. No flag changes. |
| 132      | `jmp .Take_Back_Look`                      | It jumps to `.Take_Back_Look`, always, without a question. The program goes on there. No flag changes. |
| 133      | `.Take_Back_Done:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Done`. |
| 134      | `ret`                                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 144      | `Show_Pieces:`                             | The function `Show_Pieces` begins here. What it does: Shows the size of all pieces and who is free. |
| 145      | `.Show_Pieces_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pieces_Push_Registers`. |
| 146      | `push rbx`                                 | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 147      | `sub rsp, 32`                              | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 148      | `lea rbx, [Block]`                         | It works out the address of `Block` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 149      | `.Show_Pieces_Next:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pieces_Next`. |
| 150      | `mov rdx, [rbx+Piece.size]`                | It goes to the memory at the address in `rbx` plus the distance of the field `Piece.size`, reads 8 bytes and copies them into `rdx`. The memory keeps its number. The old number in `rdx` is gone. No flag changes. |
| 151      | `mov eax, '-'`                             | It puts the letter - (code 45) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 152      | `mov r10d, '#'`                            | It puts the letter \# (code 35) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 153      | `cmp qword [rbx+Piece.free], 0`            | It compares the number in memory at the address in `rbx` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 154      | `cmove eax, r10d`                          | It copies the number in `r10d` into `eax`, but only if both numbers were equal (ZF is 1). If not, `eax` keeps its number. There is no jump. No flag changes. |
| 155      | `lea rcx, [Form]`                          | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 156      | `mov r8d, eax`                             | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 157      | `call printf`                              | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 158      | `add rbx, [rbx+Piece.size]`                | It adds the number in memory at the address in `rbx` plus the distance of the field `Piece.size` to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 159      | `lea rax, [Block+SIZE]`                    | It works out the address of `Block` plus `SIZE` (that is 256) and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 160      | `cmp rbx, rax`                             | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 161      | `jb .Show_Pieces_Next`                     | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Show_Pieces_Next`. If no, it simply goes on with the next line. |
| 162      | `mov ecx, 10`                              | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 163      | `call putchar`                             | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 164      | `.Show_Pieces_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pieces_Pop_Registers`. |
| 165      | `add rsp, 32`                              | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 166      | `pop rbx`                                  | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 167      | `ret`                                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 177      | `main:`                                    | The function `main` begins here. What it does: Asks for rooms and gives them back. |
| 178      | `.main_Push_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 179      | `push rbx`                                 | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 180      | `push r12`                                 | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 181      | `push r13`                                 | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 182      | `push r14`                                 | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 183      | `sub rsp, 40`                              | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 184      | `call Start_Heap`                          | It calls the function `Start_Heap`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Heap`. When `Start_Heap` is done, its `ret` comes back to the next line. What `Start_Heap` does: Makes one free piece out of the whole block. |
| 185      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 186      | `mov ecx, 40`                              | It puts the number 40 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 187      | `call Give`                                | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 188      | `mov rbx, rax`                             | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 189      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 190      | `mov ecx, 20`                              | It puts the number 20 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 191      | `call Give`                                | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 192      | `mov r12, rax`                             | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 193      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 194      | `mov ecx, 60`                              | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 195      | `call Give`                                | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 196      | `mov r13, rax`                             | It copies the number in `rax` into `r13`. `rax` keeps its number, the old number in `r13` is gone. No flag changes. |
| 197      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 198      | `mov rcx, rbx`                             | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 199      | `call Take_Back`                           | It calls the function `Take_Back`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Back`. When `Take_Back` is done, its `ret` comes back to the next line. What `Take_Back` does: Makes a piece free and glues free neighbors together. |
| 200      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 201      | `mov ecx, 10`                              | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 202      | `call Give`                                | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 203      | `mov r14, rax`                             | It copies the number in `rax` into `r14`. `rax` keeps its number, the old number in `r14` is gone. No flag changes. |
| 204      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 205      | `mov rcx, r12`                             | It copies the number in `r12` into `rcx`. `r12` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 206      | `call Take_Back`                           | It calls the function `Take_Back`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Back`. When `Take_Back` is done, its `ret` comes back to the next line. What `Take_Back` does: Makes a piece free and glues free neighbors together. |
| 207      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 208      | `mov rcx, r13`                             | It copies the number in `r13` into `rcx`. `r13` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 209      | `call Take_Back`                           | It calls the function `Take_Back`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Back`. When `Take_Back` is done, its `ret` comes back to the next line. What `Take_Back` does: Makes a piece free and glues free neighbors together. |
| 210      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 211      | `.main_Pop_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 212      | `xor eax, eax`                             | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 213      | `add rsp, 40`                              | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 214      | `pop r14`                                  | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 215      | `pop r13`                                  | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 216      | `pop r12`                                  | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 217      | `pop rbx`                                  | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 218      | `ret`                                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `pieces` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK052
PS> nasm -f win64 pieces.asm
PS> gcc pieces.obj -o pieces.exe
PS> gdb -q .\pieces.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7d243154b in main ()
(gdb) x/i $rip
=> 0x7ff7d243154b <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 52 pieces
```

#### Step 1 of 614, line 179: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d243154b <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437270     140702361285232        r8  0x6cb210           7123472              * rip    0x7ff7d243154c     <main+1>
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d2437140    0x00007ff7d24310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d24315e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7d2437140` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7d243154b` and is now `0x7ff7d243154c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 71 43 d2 f7 7f 00 00`. As a number that is `0x7ff7d2437140`.

#### Step 2 of 614, line 180: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d243154c <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437270     140702361285232        r8  0x6cb210           7123472              * rip    0x7ff7d243154e     <main+3>
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7d2437140
0x5ffe88:    0x00007ff7d24310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d24315e0    0x00000000005ffedc
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7d243154c` and is now `0x7ff7d243154e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 614, line 181: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d243154e <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437270     140702361285232        r8  0x6cb210           7123472              * rip    0x7ff7d2431550     <main+5>
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x00000000006c8ad0    0x0000000000000001
0x5ffe80:    0x00007ff7d2437140    0x00007ff7d24310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d24315e0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 7113424 (in hex `0x6c8ad0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff7d243154e` and is now `0x7ff7d2431550`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `d0 8a 6c 00 00 00 00 00`. As a number that is 7113424 (in hex `0x6c8ad0`).

#### Step 4 of 614, line 182: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d2431550 <main+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437270     140702361285232        r8  0x6cb210           7123472              * rip    0x7ff7d2431552     <main+7>
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe68           0x5ffe68               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
0x5ffe78:    0x0000000000000001    0x00007ff7d2437140
0x5ffe88:    0x00007ff7d24310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe70` becomes `0x5ffe68`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe68`. `rip` was `0x7ff7d2431550` and is now `0x7ff7d2431552`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe68`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 5 of 614, line 183: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d2431552 <main+7>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437270     140702361285232        r8  0x6cb210           7123472              * rip    0x7ff7d2431556     <main+11>
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x00000000006c8ad0    0x0000000000000001
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `rsp` held 6291048 (in hex `0x5ffe68`). The processor calculates 6291048 − 40 = 6291008 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe68` and is now `0x5ffe40`. `rip` was `0x7ff7d2431552` and is now `0x7ff7d2431556`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 6 of 614, line 184: `call Start_Heap`

*begin with one free piece*

```text
(gdb) x/i $rip
=> 0x7ff7d2431556 <main+11>:    call   0x7ff7d2431450 <Start_Heap.Start_Heap_Write>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437270     140702361285232        r8  0x6cb210           7123472              * rip    0x7ff7d2431450     <Start_Heap.Start_H…
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243155b    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7d243155b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Heap`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff7d2431556` and is now `0x7ff7d2431450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `5b 15 43 d2 f7 7f 00 00`. As a number that is `0x7ff7d243155b`.

#### Step 7 of 614, line 62: `lea rax, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x7ff7d2431450 <Start_Heap.Start_Heap_Write>:    lea    rax,[rip+0x5bd9]        # 0x7ff7d2437030 <Block>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d2437030     140702361284656        r8  0x6cb210           7123472              * rip    0x7ff7d2431457     <Start_Heap.Start_H…
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243155b    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437030` goes into `rax`.
- **Registers:**  `rax` was `0x7ff7d2437270` and is now `0x7ff7d2437030`. `rip` was `0x7ff7d2431450` and is now `0x7ff7d2431457`. The instruction is 7 bytes long (`48 8d 05 d9 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 614, line 63: `mov qword [rax+Piece.size], SIZE`

*it has all bytes*

```text
(gdb) x/i $rip
=> 0x7ff7d2431457 <Start_Heap.Start_Heap_Write+7>:    mov    QWORD PTR [rax],0x100
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x6cb210           7123472              * rip    0x7ff7d243145e     <Start_Heap.Start_H…
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243155b    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437030`. That is the address: `0x7ff7d2437030`. It puts the number 256 (in hex `0x100`) into the memory at `[rax+Piece.size]`. That fills 8 bytes. Before, the memory at `[rax+Piece.size]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7d2431457` and is now `0x7ff7d243145e`. The instruction is 7 bytes long (`48 c7 00 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7d2437030` were `00 00 00 00 00 00 00 00` and are now `00 01 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 256 (in hex `0x100`).

#### Step 9 of 614, line 64: `mov qword [rax+Piece.free], 1`

*nobody uses it*

```text
(gdb) x/i $rip
=> 0x7ff7d243145e <Start_Heap.Start_Heap_Write+14>:    mov    QWORD PTR [rax+0x8],0x1
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x6cb210           7123472              * rip    0x7ff7d2431466     <Start_Heap.Start_H…
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243155b    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437030`. It calculates `rax+0x8` and gets `0x7ff7d2437038`. It puts the number `1` into the memory at `[rax+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+Piece.free]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7d243145e` and is now `0x7ff7d2431466`. The instruction is 8 bytes long (`48 c7 40 08 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7d2437038` were `00 00 00 00 00 00 00 00` and are now `01 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 10 of 614, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7d2431466 <Start_Heap.Start_Heap_Write+22>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x6cb210           7123472              * rip    0x7ff7d243155b     <main+16>
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x00000000006c8ad0    0x0000000000000001
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d243155b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff7d2431466` and is now `0x7ff7d243155b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `5b 15 43 d2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 11 of 614, line 185: `call Show_Pieces`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d243155b <main+16>:    call   0x7ff7d24314fa <Show_Pieces.Show_Pieces_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x6cb210           7123472              * rip    0x7ff7d24314fa     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d2431560    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7d2431560`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Pieces`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff7d243155b` and is now `0x7ff7d24314fa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `60 15 43 d2 f7 7f 00 00`. As a number that is `0x7ff7d2431560`.

#### Step 12 of 614, line 146: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d24314fa <Show_Pieces.Show_Pieces_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x6cb210           7123472              * rip    0x7ff7d24314fb     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe38` becomes `0x5ffe30`. Then the number `0x7ff7d2437140` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe30`. `rip` was `0x7ff7d24314fa` and is now `0x7ff7d24314fb`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe30`, holds `40 71 43 d2 f7 7f 00 00`. As a number that is `0x7ff7d2437140`.

#### Step 13 of 614, line 147: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d24314fb <Show_Pieces.Show_Pieces_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x6cb210           7123472              * rip    0x7ff7d24314ff     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437140     140702361284928        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 − 32 = 6290960 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe10`. `rip` was `0x7ff7d24314fb` and is now `0x7ff7d24314ff`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 14 of 614, line 148: `lea rbx, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x7ff7d24314ff <Show_Pieces.Show_Pieces_Push_Registers+5>:    lea    rbx,[rip+0x5b2a]        # 0x7ff7d2437030 <Block>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x6cb210           7123472              * rip    0x7ff7d2431506     <Show_Pieces.Show_P…
* rbx 0x7ff7d2437030     140702361284656        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x6c8ad0           7113424                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437030` goes into `rbx`.
- **Registers:**  `rbx` was `0x7ff7d2437140` and is now `0x7ff7d2437030`. `rip` was `0x7ff7d24314ff` and is now `0x7ff7d2431506`. The instruction is 7 bytes long (`48 8d 1d 2a 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 614, line 150: `mov rdx, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff7d2431506 <Show_Pieces.Show_Pieces_Next>:    mov    rdx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x6cb210           7123472              * rip    0x7ff7d2431509     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
* rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437030`. That is the address: `0x7ff7d2437030`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rdx`. The number is 256 (in hex `0x100`). Before, `rdx` held `0x6c8ad0`. That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x6c8ad0` and is now `0x100`. `rip` was `0x7ff7d2431506` and is now `0x7ff7d2431509`. The instruction is 3 bytes long (`48 8b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437030`: `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 16 of 614, line 151: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x7ff7d2431509 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r8  0x6cb210           7123472              * rip    0x7ff7d243150e     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd5fd01c177ae     235282632898478        cs     0x33               51
  rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0xd2437030`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7d2437030` and is now `0x2d`. `rip` was `0x7ff7d2431509` and is now `0x7ff7d243150e`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 614, line 152: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x7ff7d243150e <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x6cb210           7123472              * rip    0x7ff7d2431514     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                    * r10 0x23               35                     cs     0x33               51
  rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x1c177ae`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0xd5fd01c177ae` and is now `0x23`. `rip` was `0x7ff7d243150e` and is now `0x7ff7d2431514`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 614, line 153: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x7ff7d2431514 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x6cb210           7123472              * rip    0x7ff7d2431519     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x23               35                     cs     0x33               51
  rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437030`. It calculates `rbx+0x8` and gets `0x7ff7d2437038`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431514` and is now `0x7ff7d2431519`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437038`: `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 19 of 614, line 154: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x7ff7d2431519 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x6cb210           7123472              * rip    0x7ff7d243151d     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x23               35                     cs     0x33               51
  rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so it copies nothing and `eax` keeps 45 (in hex `0x2d`).
- **Registers:**  `rip` was `0x7ff7d2431519` and is now `0x7ff7d243151d`. The instruction is 4 bytes long (`41 0f 44 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 614, line 155: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d243151d <Show_Pieces.Show_Pieces_Next+23>:    lea    rcx,[rip+0x1adc]        # 0x7ff7d2433000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x6cb210           7123472              * rip    0x7ff7d2431524     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
* rcx 0x7ff7d2433000     140702361268224        r10 0x23               35                     cs     0x33               51
  rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2433000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7d2433000`. `rip` was `0x7ff7d243151d` and is now `0x7ff7d2431524`. The instruction is 7 bytes long (`48 8d 0d dc 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 614, line 156: `mov r8d, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7d2431524 <Show_Pieces.Show_Pieces_Next+30>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                   * r8  0x2d               45                   * rip    0x7ff7d2431527     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x6cc248           7127624                eflags 0x202              [ IF ]
  rcx 0x7ff7d2433000     140702361268224        r10 0x23               35                     cs     0x33               51
  rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 45 (in hex `0x2d`). Before, `r8d` held `0x6cb210`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x6cb210` and is now `0x2d`. `rip` was `0x7ff7d2431524` and is now `0x7ff7d2431527`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 614, line 157: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d2431527 <Show_Pieces.Show_Pieces_Next+33>:    call   0x7ff7d2432720 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243152c     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784              * r10 0x5ff830           6289456                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2d` and is now `0x7`. `rcx` was `0x7ff7d2433000` and is now `0x5ffd60`. `rdx` was `0x100` and is now `0x10000`. `r8` was `0x2d` and is now `0x7ffffffffffffffc`. `r9` was `0x6cc248` and is now `0x2042`. `r10` was `0x23` and is now `0x5ff830`. `r11` was `0x5ffe88` and is now `0x5ffc60`. `rip` was `0x7ff7d2431527` and is now `0x7ff7d243152c`. The instruction is 5 bytes long (`e8 f4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 614, line 158: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x7ff7d243152c <Show_Pieces.Show_Pieces_Next+38>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243152f     <Show_Pieces.Show_P…
* rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437030`. That is the address: `0x7ff7d2437030`. `rbx` held `0x7ff7d2437030`. The memory at `[rbx+Piece.size]` holds 256 (in hex `0x100`). The processor calculates 0x7ff7d2437030 + 256 = 0x7ff7d2437130 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7d2437030` and is now `0x7ff7d2437130`. `rip` was `0x7ff7d243152c` and is now `0x7ff7d243152f`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437030`: `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 24 of 614, line 159: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x7ff7d243152f <Show_Pieces.Show_Pieces_Next+41>:    lea    rax,[rip+0x5bfa]        # 0x7ff7d2437130 <initialized>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431536     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437130` goes into `rax`.
- **Registers:**  `rax` was `0x7` and is now `0x7ff7d2437130`. `rip` was `0x7ff7d243152f` and is now `0x7ff7d2431536`. The instruction is 7 bytes long (`48 8d 05 fa 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 614, line 160: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7d2431536 <Show_Pieces.Show_Pieces_Next+48>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431539     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7d2437130`, with `rax`, which holds `0x7ff7d2437130`. Secretly it subtracts: 0x7ff7d2437130 − 0x7ff7d2437130 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431536` and is now `0x7ff7d2431539`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 614, line 161: `jb .Show_Pieces_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7d2431539 <Show_Pieces.Show_Pieces_Next+51>:    jb     0x7ff7d2431506 <Show_Pieces.Show_Pieces_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243153b     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d2431539` and is now `0x7ff7d243153b`. The instruction is 2 bytes long (`72 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 614, line 162: `mov ecx, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7d243153b <Show_Pieces.Show_Pieces_Next+53>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431540     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0xa                10                     r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd60`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0xa`. `rip` was `0x7ff7d243153b` and is now `0x7ff7d2431540`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 614, line 163: `call putchar`

*end the line*

```text
(gdb) x/i $rip
=> 0x7ff7d2431540 <Show_Pieces.Show_Pieces_Next+58>:    call   0x7ff7d24328b0 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431545     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912      * r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7d2437130` and is now `0xa`. `rcx` was `0xa` and is now `0x5ffdc0`. `r9` was `0x2042` and is now `0x1`. `r10` was `0x5ff830` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff7d2431540` and is now `0x7ff7d2431545`. The instruction is 5 bytes long (`e8 6b 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 614, line 165: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d2431545 <Show_Pieces.Show_Pieces_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431549     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff7d2437140    0x00007ff7d2431560
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 32 = 6290992 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe30`. `rip` was `0x7ff7d2431545` and is now `0x7ff7d2431549`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 30 of 614, line 166: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d2431549 <Show_Pieces.Show_Pieces_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243154a     <Show_Pieces.Show_P…
* rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d2431560    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7d2437140`. Then `rsp` becomes 8 larger: `0x5ffe30` becomes `0x5ffe38`.
- **Registers:**  `rbx` was `0x7ff7d2437130` and is now `0x7ff7d2437140`. `rsp` was `0x5ffe30` and is now `0x5ffe38`. `rip` was `0x7ff7d2431549` and is now `0x7ff7d243154a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe30`. There stood `40 71 43 d2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 614, line 167: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7d243154a <Show_Pieces.Show_Pieces_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431560     <main+21>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x00000000006c8ad0    0x0000000000000001
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d2431560`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff7d243154a` and is now `0x7ff7d2431560`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `60 15 43 d2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 32 of 614, line 186: `mov ecx, 40`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff7d2431560 <main+21>:    mov    ecx,0x28
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431565     <main+26>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x28               40                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x00000000006c8ad0    0x0000000000000001
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x28`. `rip` was `0x7ff7d2431560` and is now `0x7ff7d2431565`. The instruction is 5 bytes long (`b9 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 614, line 187: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff7d2431565 <main+26>:    call   0x7ff7d2431467 <Give.Give_Start>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431467     <Give.Give_Start>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7d243156a`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff7d2431565` and is now `0x7ff7d2431467`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `6a 15 43 d2 f7 7f 00 00`. As a number that is `0x7ff7d243156a`.

#### Step 34 of 614, line 77: `lea r10d, [rcx+Piece_size+15]`

*add the header and a rest*

```text
(gdb) x/i $rip
=> 0x7ff7d2431467 <Give.Give_Start>:    lea    r10d,[rcx+0x1f]
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243146b     <Give.Give_Start+4>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x28               40                   * r10 0x47               71                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rcx` holds 40 (in hex `0x28`). The result 71 (in hex `0x47`) goes into `r10d`.
- **Registers:**  `r10` was `0x7ffd15fe9e80` and is now `0x47`. `rip` was `0x7ff7d2431467` and is now `0x7ff7d243146b`. The instruction is 4 bytes long (`44 8d 51 1f`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 614, line 78: `and r10d, ~15`

*round to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x7ff7d243146b <Give.Give_Start+4>:    and    r10d,0xfffffff0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243146f     <Give.Give_Start+8>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x28               40                   * r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0100 0111 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0100 0000 result = 64`
- **Registers:**  `r10` was `0x47` and is now `0x40`. `rip` was `0x7ff7d243146b` and is now `0x7ff7d243146f`. The instruction is 4 bytes long (`41 83 e2 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 35 of the 614 steps of `pieces`.** You find all of them in the extra book [39-allocator.pdf](../textbook/steps/39-allocator.pdf).

The other steps follow in [Week 53a](../WEEK053/WEEK053a.md).

---

## More Programs

The extra book [39-allocator.pdf](../textbook/steps/39-allocator.pdf) shows the steps of the other programs of this chapter, too: `arena` (207), `bestfit` (562), `broken` (15), `fixed` (15), `order` (10), `total` (131).

[Back to Week 52](WEEK052.md)
