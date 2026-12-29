# Week 13a: Every Line and Every Step in GDB

This is the second notebook of [Week 13](WEEK013.md), *Windows, Memory and Your Program: Kernel, Processes and Virtual Memory*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `where.asm`: the source code

```nasm
;
; FILE: where.asm
;
; DESCRIPTION:
; Shows at which addresses the parts of a program lie in memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern GetProcessHeap                                           ; gives the heap of the program
extern HeapAlloc                                                ; gets memory from a heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HEAP_BYTES                    equ 64                            ; bytes that we want from the heap

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Code:
  db        "code   %p", 10, 0                                  ; line for the code
Text_Data:
  db        "data   %p", 10, 0                                  ; line for the data
Text_Room:
  db        "room   %p", 10, 0                                  ; line for the empty room
Text_Heap:
  db        "heap   %p", 10, 0                                  ; line for the heap
Text_Stack:
  db        "stack  %p", 10, 0                                  ; line for the stack

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Room:
  resb      16                                                  ; 16 bytes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows five addresses.
;
; @details One line for the code, the data, the empty room, the heap and the stack.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Code:
  lea       rcx, [Text_Code]                                    ; load address of the line
  lea       rdx, [main]                                         ; load address of the code
  call      printf                                              ; show it
.main_Data:
  lea       rcx, [Text_Data]                                    ; load address of the line
  lea       rdx, [Text_Code]                                    ; load address of the data
  call      printf                                              ; show it
.main_Room:
  lea       rcx, [Text_Room]                                    ; load address of the line
  lea       rdx, [Room]                                         ; load address of the empty room
  call      printf                                              ; show it
.main_Heap:
  call      GetProcessHeap                                      ; ask Windows for the heap
  mov       rcx, rax                                            ; load the heap
  xor       edx, edx                                            ; load no special wishes
  mov       r8d, HEAP_BYTES                                     ; load the number of bytes
  call      HeapAlloc                                           ; get them
  lea       rcx, [Text_Heap]                                    ; load address of the line
  mov       rdx, rax                                            ; load address of the new bytes
  call      printf                                              ; show it
.main_Stack:
  lea       rcx, [Text_Stack]                                   ; load address of the line
  mov       rdx, rsp                                            ; load address of the stack top
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 12       | `default rel`           | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern GetProcessHeap` | `GetProcessHeap` is not in this file. The linker finds it in a library. |
| 15       | `extern HeapAlloc`      | `HeapAlloc` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`         | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`           | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `HEAP_BYTES equ 64`     | It gives a number a name: `HEAP_BYTES` means `64` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`         | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Text_Code:`            | A name for the memory that follows. In the code, `Text_Code` is the address of its first byte, and `[Text_Code]` is what lies there. |
| 28       | `db "code %p", 10, 0`   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Data:`            | A name for the memory that follows. In the code, `Text_Data` is the address of its first byte, and `[Text_Data]` is what lies there. |
| 30       | `db "data %p", 10, 0`   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 31       | `Text_Room:`            | A name for the memory that follows. In the code, `Text_Room` is the address of its first byte, and `[Text_Room]` is what lies there. |
| 32       | `db "room %p", 10, 0`   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 33       | `Text_Heap:`            | A name for the memory that follows. In the code, `Text_Heap` is the address of its first byte, and `[Text_Heap]` is what lies there. |
| 34       | `db "heap %p", 10, 0`   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 35       | `Text_Stack:`           | A name for the memory that follows. In the code, `Text_Stack` is the address of its first byte, and `[Text_Stack]` is what lies there. |
| 36       | `db "stack %p", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 42       | `section .bss`          | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 43       | `Room:`                 | A name for the memory that follows. In the code, `Room` is the address of its first byte, and `[Room]` is what lies there. |
| 44       | `resb 16`               | It reserves room in memory: `16` times 1 byte. It is 0 when the program starts. |
| 50       | `section .text`         | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `main:`                 | The function `main` begins here. What it does: Shows five addresses. |
| 61       | `.main_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 62       | `sub rsp, 40`           | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 63       | `.main_Code:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Code`. |
| 64       | `lea rcx, [Text_Code]`  | It works out the address of `Text_Code` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `lea rdx, [main]`       | It works out the address of `main` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 67       | `.main_Data:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Data`. |
| 68       | `lea rcx, [Text_Data]`  | It works out the address of `Text_Data` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `lea rdx, [Text_Code]`  | It works out the address of `Text_Code` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 71       | `.main_Room:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Room`. |
| 72       | `lea rcx, [Text_Room]`  | It works out the address of `Text_Room` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `lea rdx, [Room]`       | It works out the address of `Room` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 75       | `.main_Heap:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Heap`. |
| 76       | `call GetProcessHeap`   | It calls the function `GetProcessHeap`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `GetProcessHeap`. When `GetProcessHeap` is done, its `ret` comes back to the next line. What `GetProcessHeap` does: gives the heap of the program. |
| 77       | `mov rcx, rax`          | It copies the number in `rax` into `rcx`. `rax` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 78       | `xor edx, edx`          | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 79       | `mov r8d, HEAP_BYTES`   | It puts the number `HEAP_BYTES` (that is 64) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 80       | `call HeapAlloc`        | It calls the function `HeapAlloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `HeapAlloc`. When `HeapAlloc` is done, its `ret` comes back to the next line. What `HeapAlloc` does: gets memory from a heap. |
| 81       | `lea rcx, [Text_Heap]`  | It works out the address of `Text_Heap` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `mov rdx, rax`          | It copies the number in `rax` into `rdx`. `rax` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 83       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 84       | `.main_Stack:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Stack`. |
| 85       | `lea rcx, [Text_Stack]` | It works out the address of `Text_Stack` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 86       | `mov rdx, rsp`          | It copies the number in `rsp` into `rdx`. `rsp` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 87       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 88       | `.main_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 89       | `xor eax, eax`          | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 90       | `add rsp, 40`           | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 91       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `where` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK013
PS> nasm -f win64 where.asm
PS> gcc where.obj -o where.exe
PS> gdb -q .\where.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff785f21450 in main ()
(gdb) x/i $rip
=> 0x7ff785f21450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 13 where
```

#### Step 1 of 24, line 62: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff785f21450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff785f27190     140701080908176        r8  0x7e71e0           8286688              * rip    0x7ff785f21454     <main.main_Code>
  rbx 0x7ff785f27050     140701080907856        r9  0x7e36f8           8271608                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xba72d0151876     205002280081526        cs     0x33               51
  rdx 0x7ddef0           8249072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff785f27050
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff785f21450` and is now `0x7ff785f21454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 24, line 64: `lea rcx, [Text_Code]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff785f21454 <main.main_Code>:    lea    rcx,[rip+0x1ba5]        # 0x7ff785f23000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff785f27190     140701080908176        r8  0x7e71e0           8286688              * rip    0x7ff785f2145b     <main.main_Code+7>
  rbx 0x7ff785f27050     140701080907856        r9  0x7e36f8           8271608                eflags 0x206              [ PF IF ]
* rcx 0x7ff785f23000     140701080891392        r10 0xba72d0151876     205002280081526        cs     0x33               51
  rdx 0x7ddef0           8249072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff785f27050
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff785f23000` goes into `rcx`. This is the address of `Text_Code`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff785f23000`. `rip` was `0x7ff785f21454` and is now `0x7ff785f2145b`. The instruction is 7 bytes long (`48 8d 0d a5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 24, line 65: `lea rdx, [main]`

*load address of the code*

```text
(gdb) x/i $rip
=> 0x7ff785f2145b <main.main_Code+7>:    lea    rdx,[rip+0xffffffffffffffee]        # 0x7ff785f21450 <main>
(gdb) stepi
(gdb) info registers
  rax 0x7ff785f27190     140701080908176        r8  0x7e71e0           8286688              * rip    0x7ff785f21462     <main.main_Code+14>
  rbx 0x7ff785f27050     140701080907856        r9  0x7e36f8           8271608                eflags 0x206              [ PF IF ]
  rcx 0x7ff785f23000     140701080891392        r10 0xba72d0151876     205002280081526        cs     0x33               51
* rdx 0x7ff785f21450     140701080884304        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff785f27050
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff785f21450` goes into `rdx`.
- **Registers:**  `rdx` was `0x7ddef0` and is now `0x7ff785f21450`. `rip` was `0x7ff785f2145b` and is now `0x7ff785f21462`. The instruction is 7 bytes long (`48 8d 15 ee ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 24, line 66: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff785f21462 <main.main_Code+14>:    call   0x7ff785f22620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f21467     <main.main_Data>
  rbx 0x7ff785f27050     140701080907856      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f21450
0x5ffe70:    0x00000000007e71e0    0x00000000007e36f8
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff785f27190` and is now `0x18`. `rcx` was `0x7ff785f23000` and is now `0x5ffdb0`. `rdx` was `0x7ff785f21450` and is now `0x10000`. `r8` was `0x7e71e0` and is now `0x7ffffffffffffffc`. `r9` was `0x7e36f8` and is now `0x2042`. `r10` was `0xba72d0151876` and is now `0x5ffa70`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff785f21462` and is now `0x7ff785f21467`. The instruction is 5 bytes long (`e8 b9 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 24, line 68: `lea rcx, [Text_Data]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff785f21467 <main.main_Data>:    lea    rcx,[rip+0x1b9d]        # 0x7ff785f2300b <Text_Data>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f2146e     <main.main_Data+7>
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff785f2300b     140701080891403        r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f21450
0x5ffe70:    0x00000000007e71e0    0x00000000007e36f8
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff785f2300b` goes into `rcx`. This is the address of `Text_Data`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff785f2300b`. `rip` was `0x7ff785f21467` and is now `0x7ff785f2146e`. The instruction is 7 bytes long (`48 8d 0d 9d 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 24, line 69: `lea rdx, [Text_Code]`

*load address of the data*

```text
(gdb) x/i $rip
=> 0x7ff785f2146e <main.main_Data+7>:    lea    rdx,[rip+0x1b8b]        # 0x7ff785f23000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f21475     <main.main_Data+14>
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff785f2300b     140701080891403        r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x7ff785f23000     140701080891392        r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f21450
0x5ffe70:    0x00000000007e71e0    0x00000000007e36f8
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff785f23000` goes into `rdx`. This is the address of `Text_Code`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff785f23000`. `rip` was `0x7ff785f2146e` and is now `0x7ff785f21475`. The instruction is 7 bytes long (`48 8d 15 8b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 24, line 70: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff785f21475 <main.main_Data+14>:    call   0x7ff785f22620 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f2147a     <main.main_Room>
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f23000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff785f2300b` and is now `0x5ffdb0`. `rdx` was `0x7ff785f23000` and is now `0x10000`. `rip` was `0x7ff785f21475` and is now `0x7ff785f2147a`. The instruction is 5 bytes long (`e8 a6 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 24, line 72: `lea rcx, [Text_Room]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff785f2147a <main.main_Room>:    lea    rcx,[rip+0x1b95]        # 0x7ff785f23016 <Text_Room>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f21481     <main.main_Room+7>
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff785f23016     140701080891414        r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f23000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff785f23016` goes into `rcx`. This is the address of `Text_Room`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff785f23016`. `rip` was `0x7ff785f2147a` and is now `0x7ff785f21481`. The instruction is 7 bytes long (`48 8d 0d 95 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 24, line 73: `lea rdx, [Room]`

*load address of the empty room*

```text
(gdb) x/i $rip
=> 0x7ff785f21481 <main.main_Room+7>:    lea    rdx,[rip+0x5ba8]        # 0x7ff785f27030 <Room>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f21488     <main.main_Room+14>
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff785f23016     140701080891414        r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x7ff785f27030     140701080907824        r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f23000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff785f27030` goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff785f27030`. `rip` was `0x7ff785f21481` and is now `0x7ff785f21488`. The instruction is 7 bytes long (`48 8d 15 a8 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 24, line 74: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff785f21488 <main.main_Room+14>:    call   0x7ff785f22620 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f2148d     <main.main_Heap>
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f27030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff785f23016` and is now `0x5ffdb0`. `rdx` was `0x7ff785f27030` and is now `0x10000`. `rip` was `0x7ff785f21488` and is now `0x7ff785f2148d`. The instruction is 5 bytes long (`e8 93 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 10 of the 24 steps of `where`.** You find all of them in the extra book [11-system.pdf](../textbook/steps/11-system.pdf).

The other steps follow in [Week 14a](../WEEK014/WEEK014a.md).

---

[Back to Week 13](WEEK013.md)
